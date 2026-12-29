FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN RAW_SUB="raw" \
    && GH_DOM="githubusercontent.com" \
    && APT_FAST_PATH="ilikenwf/apt-fast/master/apt-fast" \
    && apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl aria2 git sudo gh \
    && curl -fsSL "https://${RAW_SUB}.${GH_DOM}/${APT_FAST_PATH}" -o /usr/local/sbin/apt-fast \
    && chmod +x /usr/local/sbin/apt-fast \
    && printf '%s\n' \
       '_APTMGR=apt-get' \
       'DOWNLOADBEFORE=true' \
       '_MAXNUM=16' \
       '_MAXCONPERSRV=10' \
       '_SPLITCON=8' \
       '_MINSPLITSZ=1M' \
       'DLLIST=/tmp/apt-fast.list' \
       '_DOWNLOADER="aria2c --no-conf -c -j ${_MAXNUM} -x ${_MAXCONPERSRV} -s ${_SPLITCON} --min-split-size=${_MINSPLITSZ} --stream-piece-selector=default -i ${DLLIST} --connect-timeout=600 --timeout=600 -m0 --header=\"Accept: */*\""' \
       > /etc/apt-fast.conf \
    && rm -rf /var/lib/apt/lists/*
