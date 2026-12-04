#!/bin/bash -evx

set -o pipefail

function usage() {
    echo -e "Usage:

    ./$(basename "${0}")
    "
}

if [ "${1}" == "-h" ]; then
    usage
    exit 0
fi

function setup_ceremony_tool() {
    # If we've been given a path to an executable to use, just use that.
    if [ -n "${CEREMONY_BIN_2026}" ] && [ -x "${CEREMONY_BIN_2026}" ]; then
        export CEREMONY_BIN="${CEREMONY_BIN_2026}"
        return 0
    fi

    TOOLS="/tmp/ceremony-tools"

    # This version was the most recent Boulder release at the time we prepared
    # this ceremony demo.
    CEREMONY_VER="v0.20261201.0"

    export CEREMONY_BIN="${TOOLS}/bin/${CEREMONY_VER}/ceremony"
    if [ -x "${CEREMONY_BIN}" ]; then
        return 0
    fi

    if [ ! -d "${TOOLS}/boulder" ]; then
        git clone https://github.com/letsencrypt/boulder/ "${TOOLS}/boulder"
    fi

    cd "${TOOLS}/boulder"
    git checkout "${CEREMONY_VER}"
    make
    cd -

    mkdir -p "$(dirname ${CEREMONY_BIN})"
    cp "${TOOLS}/boulder/bin/ceremony" "${CEREMONY_BIN}"
}

setup_ceremony_tool

CEREMONY_DIR="$(dirname ${BASH_SOURCE[0]})"
cd "${CEREMONY_DIR}"

CEREMONY_YEAR="$(basename ${CEREMONY_DIR})"
echo "Running ${CEREMONY_YEAR} ceremony with tooling at ${CEREMONY_VER}"

# Generate MTC keys
${CEREMONY_BIN} --config 44947.5.1-key.yaml
${CEREMONY_BIN} --config 44947.5.2-key.yaml
${CEREMONY_BIN} --config 44947.5.3-key.yaml
${CEREMONY_BIN} --config 44947.5.4-key.yaml
${CEREMONY_BIN} --config 44947.5.5-key.yaml
${CEREMONY_BIN} --config 44947.5.6-key.yaml
${CEREMONY_BIN} --config 44947.5.7-key.yaml
${CEREMONY_BIN} --config 44947.5.8-key.yaml

# Generate MTC certificates
${CEREMONY_BIN} --config 44947.5.1-cert.yaml
${CEREMONY_BIN} --config 44947.5.2-cert.yaml
${CEREMONY_BIN} --config 44947.5.3-cert.yaml
${CEREMONY_BIN} --config 44947.5.4-cert.yaml
${CEREMONY_BIN} --config 44947.5.5-cert.yaml
${CEREMONY_BIN} --config 44947.5.6-cert.yaml
${CEREMONY_BIN} --config 44947.5.7-cert.yaml
${CEREMONY_BIN} --config 44947.5.8-cert.yaml

# NOTE: there is no openssl validation we can do, like other ceremonies, because
# they are unsigned.
 
for c in *.cert.pem; do
    openssl x509 -text -noout -out ${c%.*}.txt -in $c
done
