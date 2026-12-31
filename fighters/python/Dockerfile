# A normal install compiles Python's own modules to .pyc files once. The official images
# delete those to be small, and then every single start would compile them again.
FROM python:3-slim-trixie AS cpython-app
RUN python3 -m compileall -q -x site-packages "$(python3 -c 'import sysconfig; print(sysconfig.get_path("stdlib"))')"

FROM cpython-app AS cpython-dev
RUN python3 -m pip install --no-cache-dir mypy

FROM pypy:3-slim-trixie AS pypy-app
RUN pypy3 -m compileall -q -x site-packages "$(pypy3 -c 'import sysconfig; print(sysconfig.get_path("stdlib"))')"

# From 1.19 on mypy needs librt and ast-serialize, two compiled packages that don't exist for PyPy.
# https://github.com/python/mypy/issues/20329
FROM pypy-app AS pypy-dev
RUN pypy3 -m pip install --no-cache-dir 'mypy<1.19'
