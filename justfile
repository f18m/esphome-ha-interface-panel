# ESPHome commands. Requires `esphome` on PATH.

config_file := env_var_or_default("CONFIG_FILE", "interface-panel.yaml")
locally_attached := env_var_or_default("LOCALLY_ATTACHED", "0")
target_device := env_var_or_default("TARGET_DEVICE", "")
device_args := if locally_attached == "1" { "--device /dev/ttyACM0" } else { "--device " + target_device }

flash-main:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ "{{locally_attached}}" != "1" && -z "{{target_device}}" ]]; then
        echo 'TARGET_DEVICE is required for OTA. Example: just flash-main target_device=192.0.2.10' >&2
        exit 1
    fi
    echo "Flashing the MAIN firmware..."
    esphome run {{device_args}} {{config_file}}

upload-main:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ "{{locally_attached}}" != "1" && -z "{{target_device}}" ]]; then
        echo 'TARGET_DEVICE is required for OTA. Example: just upload-main target_device=192.0.2.10' >&2
        exit 1
    fi
    echo "Uploading the MAIN firmware..."
    esphome upload {{device_args}} {{config_file}}

validate-main:
    echo "Validating the MAIN firmware..."
    esphome config {{config_file}} >{{config_file}}.validated
    echo "Compiling the MAIN firmware..."
    esphome compile {{config_file}}

clean:
    echo "Cleaning build files..."
    esphome clean {{config_file}}

# Test with the SDL emulator locally.
test-local:
    echo "Running local tests (without flashing)..."
    esphome run --no-logs dev-sdl.yaml

test-validate:
    echo "Validating the configuration files..."
    esphome config dev-sdl.yaml >dev-sdl.yaml.validated

# Historical standalone experiment.
flash-self-contained:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ "{{locally_attached}}" != "1" && -z "{{target_device}}" ]]; then
        echo 'TARGET_DEVICE is required for OTA. Example: just flash-self-contained target_device=192.0.2.10' >&2
        exit 1
    fi
    echo "Flashing the self-contained ESPHome device..."
    esphome run {{device_args}} self-contained.yaml
