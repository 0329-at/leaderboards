/* Runs one command, asks it questions one at a time and times every answer from outside.

     clock [-t] QUESTIONS SECONDS LEAST LIMIT ERRORS -- COMMAND...

   Asks the lines of QUESTIONS in order. With SECONDS above 0 it starts over at the end of the
   file and stops after SECONDS and at least LEAST answers. LIMIT seconds is when it gives up.
   Prints one line per answer, "since_start_ns took_ns answer", and then
   "end wall_ns cpu_ns peak_bytes tree_bytes exit signal".
   peak_bytes is the largest single process. With -t, tree_bytes is the most memory the whole
   family of processes held at once, looked at every 2 ms. That slows things down, so a run with
   -t is never used for its times.

     clock -y

   The yardstick: the same fixed work every time, first arithmetic, then jumps through 32 MiB.
   Prints "arithmetic_ns jumps_ns", so machines from different days can be compared. */
#define _GNU_SOURCE
#include <ctype.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#ifdef __APPLE__
#include <libproc.h>
#endif

#define SECOND 1000000000LL

static long long now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return SECOND * t.tv_sec + t.tv_nsec;
}

static void die(const char *what) {
    perror(what);
    exit(125);
}

/* Memory held by every process in the child's session, shared pages split between them. */
static long long family(pid_t leader) {
    long long total = 0;
#ifdef __APPLE__
    pid_t ids[1024];
    int n = proc_listpgrppids(leader, ids, sizeof ids);
    for (int i = 0; i < n; i++) {
        struct rusage_info_v2 u;
        if (!proc_pid_rusage(ids[i], RUSAGE_INFO_V2, (rusage_info_t *)&u)) total += (long long)u.ri_phys_footprint;
    }
#else
    DIR *all = opendir("/proc");
    if (!all) return 0;
    for (struct dirent *e; (e = readdir(all));) {
        if (!isdigit((unsigned char)e->d_name[0])) continue;
        char path[300], text[512];
        snprintf(path, sizeof path, "/proc/%s/stat", e->d_name);
        FILE *f = fopen(path, "r");
        if (!f) continue;
        size_t len = fread(text, 1, sizeof text - 1, f);
        fclose(f);
        text[len] = 0;
        int session = 0;
        char *after = strrchr(text, ')');
        if (!after || sscanf(after + 1, " %*c %*d %*d %d", &session) != 1 || session != leader) continue;
        snprintf(path, sizeof path, "/proc/%s/smaps_rollup", e->d_name);
        if (!(f = fopen(path, "r"))) continue;
        long long kib;
        while (fgets(text, sizeof text, f)) {
            if (sscanf(text, "Pss: %lld kB", &kib) == 1) total += kib * 1024;
        }
        fclose(f);
    }
    closedir(all);
#endif
    return total;
}

static char *slurp(const char *path, size_t *len) {
    FILE *f = fopen(path, "r");
    if (!f) die(path);
    char *text = NULL;
    size_t used = 0, got;
    do {
        text = realloc(text, used + 65537);
        if (!text) die("realloc");
        used += got = fread(text + used, 1, 65536, f);
    } while (got);
    fclose(f);
    text[used] = 0;
    *len = used;
    return text;
}

static int yardstick(void) {
    enum { CELLS = 1 << 23 };
    unsigned *cells = malloc(CELLS * sizeof *cells), x = 1;
    if (!cells) die("malloc");
    long long start = now();
    for (unsigned i = 0; i < 100000000; i++) x = (x ^ x >> 13) * 1597334677u + i;
    long long added = now();
    /* A full-period generator visits every cell once, in an order nobody can guess. */
    for (unsigned i = 0; i < CELLS; i++) cells[i] = (i * 1664525u + 1013904223u) % CELLS;
    unsigned at = x % CELLS;
    long long ready = now();
    for (unsigned i = 0; i < 4000000; i++) at = cells[at];
    long long jumped = now();
    if (at == CELLS) puts("never"); /* so the work can't be left out */
    printf("%lld %lld\n", added - start, jumped - ready);
    return x == 0 && at == 0 ? 1 : 0;
}

int main(int argc, char **argv) {
    if (argc > 1 && !strcmp(argv[1], "-y")) return yardstick();
    int tree = argc > 1 && !strcmp(argv[1], "-t");
    argv += tree;
    argc -= tree;
    if (argc < 8 || strcmp(argv[6], "--")) {
        fputs("usage: clock [-t] QUESTIONS SECONDS LEAST LIMIT ERRORS -- COMMAND...\n", stderr);
        return 125;
    }
    size_t len;
    char *questions = slurp(argv[1], &len);
    long long seconds = (long long)(atof(argv[2]) * SECOND), limit = (long long)(atof(argv[4]) * SECOND);
    long least = atol(argv[3]);
    int errors = open(argv[5], O_WRONLY | O_CREAT | O_TRUNC, 0644), in[2], out[2];
    if (errors < 0) die(argv[5]);
    if (pipe(in) || pipe(out)) die("pipe");
    fcntl(in[1], F_SETFD, FD_CLOEXEC);
    fcntl(out[0], F_SETFD, FD_CLOEXEC);
    signal(SIGPIPE, SIG_IGN);

    long long start = now();
    pid_t pid = fork();
    if (pid < 0) die("fork");
    if (!pid) {
        setsid();
        signal(SIGPIPE, SIG_DFL);
        if (dup2(in[0], 0) < 0 || dup2(out[1], 1) < 0 || dup2(errors, 2) < 0) _exit(126);
        close(in[0]);
        close(out[1]);
        close(errors);
        execvp(argv[7], argv + 7);
        perror(argv[7]);
        _exit(127);
    }
    close(in[0]);
    close(out[1]);

    long long most = 0;
    int open_ended = seconds > 0, late = 0;
    char *at = questions;
    for (long asked = 0;; asked++) {
        if (at >= questions + len) {
            if (!open_ended) break;
            at = questions;
        }
        if (open_ended && asked >= least && now() - start >= seconds) break;
        char *end = strchr(at, '\n');
        if (!end) break;
        long long sent = now();
        if (write(in[1], at, (size_t)(end + 1 - at)) < 0) break;
        at = end + 1;

        char said[64];
        size_t used = 0;
        while (used < sizeof said - 1 && !(used && said[used - 1] == '\n')) {
            struct pollfd ready = {out[0], POLLIN, 0};
            int woke = poll(&ready, 1, tree ? 2 : 1000);
            if (tree) {
                long long held = family(pid);
                if (held > most) most = held;
            }
            if (now() - start > limit) {
                late = 1;
                goto stop;
            }
            if (!woke || (woke < 0 && errno == EINTR)) continue;
            ssize_t got = read(out[0], said + used, sizeof said - 1 - used);
            if (got <= 0) goto stop;
            used += (size_t)got;
        }
        long long heard = now();
        said[used - (used && said[used - 1] == '\n')] = 0;
        printf("%lld %lld %s\n", heard - start, heard - sent, said);
    }
stop:
    close(in[1]);
    /* A program that ignores the end of its input gets two seconds to leave.
       With no questions at all this is a build, and a build gets the whole limit. */
    long long grace = len ? 2 * SECOND : limit;
    int status = 0;
    struct rusage u;
    for (long long closed = now();;) {
        pid_t got = wait4(pid, &status, WNOHANG, &u);
        if (got == pid) break;
        if (got < 0 && errno != EINTR) die("wait4");
        if (late || now() - closed > grace) {
            late = 1;
            killpg(pid, SIGKILL);
        }
        if (tree) {
            long long held = family(pid);
            if (held > most) most = held;
        }
        nanosleep(&(struct timespec){0, 200000}, NULL);
    }
    long long wall = now() - start;
#ifdef __APPLE__
    long long peak = u.ru_maxrss;
#else
    long long peak = u.ru_maxrss * 1024LL;
#endif
    long long cpu = SECOND * (u.ru_utime.tv_sec + u.ru_stime.tv_sec) + 1000LL * (u.ru_utime.tv_usec + u.ru_stime.tv_usec);
    printf("end %lld %lld %lld %lld %d %d\n", wall, cpu, peak, most > peak ? most : peak, WIFEXITED(status) ? WEXITSTATUS(status) : -1,
           late ? SIGALRM : WIFSIGNALED(status) ? WTERMSIG(status) : 0);
    return 0;
}
