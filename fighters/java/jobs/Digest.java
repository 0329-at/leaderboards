package jobs;

import java.nio.ByteBuffer;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class Digest {
    public static int run(int seed, int n, int rounds) {
        try {
            var sha = MessageDigest.getInstance("SHA-256");
            byte[] data = sha.digest(new Dice(seed).bytes(n));
            for (int r = 0; r < rounds; r++) data = sha.digest(data);
            return ByteBuffer.wrap(data).getInt();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
