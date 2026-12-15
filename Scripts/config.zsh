# Sourced by the packaging scripts from the project root.
# Only read the listed literal values. Never evaluate .env as shell code.
if [[ -f .env ]]; then
    while IFS= read -r line || [[ -n $line ]]; do
        line=${line%$'\r'}
        case "$line" in
            BUNDLE_ID=*) : "${BUNDLE_ID:=${line#*=}}" ;;
            SIGN_IDENTITY=*) : "${SIGN_IDENTITY:=${line#*=}}" ;;
            NOTARY_PROFILE=*) : "${NOTARY_PROFILE:=${line#*=}}" ;;
            TEAM_ID=*) : "${TEAM_ID:=${line#*=}}" ;;
        esac
    done < .env
fi
: "${BUNDLE_ID:=$(plutil -extract CFBundleIdentifier raw -o - Config/Info.plist)}"
if [[ ! "$BUNDLE_ID" =~ '^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$' ]]; then
    print -u2 'Invalid BUNDLE_ID.'
    exit 1
fi

function require_developer_id {
    if [[ -z ${SIGN_IDENTITY:-} || ! "${TEAM_ID:-}" =~ '^[A-Z0-9]{10}$' ]]; then
        print -u2 'Set SIGN_IDENTITY and TEAM_ID in .env to use Developer ID signing.'
        exit 1
    fi
}

function verify_developer_id {
    require_developer_id
    local requirement="anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and certificate leaf[subject.OU] = \"$TEAM_ID\" and identifier \"$BUNDLE_ID\""
    /usr/bin/codesign --verify --strict --verbose=2 -R="$requirement" "$1"
}
