# common/value_resolver.sh — expand a persona JSON into flat key=value lines
# that resetprop can apply. Writes to config/device_identity.conf.

persona_to_conf() {
  local json="$1"
  local out="$2"

  local BRAND MANUFACTURER MODEL DEVICE PRODUCT BOARD HARDWARE
  local SDK_INT RELEASE ID INCREMENTAL SECURITY_PATCH FINGERPRINT RADIO

  BRAND=$(json_field "$json" BRAND)
  MANUFACTURER=$(json_field "$json" MANUFACTURER)
  MODEL=$(json_field "$json" MODEL)
  DEVICE=$(json_field "$json" DEVICE)
  PRODUCT=$(json_field "$json" PRODUCT)
  BOARD=$(json_field "$json" BOARD)
  HARDWARE=$(json_field "$json" HARDWARE)
  SDK_INT=$(json_field "$json" SDK_INT)
  RELEASE=$(json_field "$json" RELEASE)
  ID=$(json_field "$json" ID)
  INCREMENTAL=$(json_field "$json" INCREMENTAL)
  SECURITY_PATCH=$(json_field "$json" SECURITY_PATCH)
  FINGERPRINT=$(json_field "$json" FINGERPRINT)
  RADIO=$(json_field "$json" RADIO)

  : > "$out"

  # Per-partition variants (system, vendor, odm, system_ext, product, bootimage)
  for P in system vendor odm system_ext product bootimage; do
    [ -n "$BRAND" ]        && echo "ro.product.$P.brand=$BRAND"               >> "$out"
    [ -n "$MANUFACTURER" ] && echo "ro.product.$P.manufacturer=$MANUFACTURER" >> "$out"
    [ -n "$MODEL" ]        && echo "ro.product.$P.model=$MODEL"               >> "$out"
    [ -n "$DEVICE" ]       && echo "ro.product.$P.device=$DEVICE"             >> "$out"
    [ -n "$PRODUCT" ]      && echo "ro.product.$P.name=$PRODUCT"              >> "$out"
  done

  # Legacy top-level (many apps read these directly)
  [ -n "$BRAND" ]        && echo "ro.product.brand=$BRAND"               >> "$out"
  [ -n "$MANUFACTURER" ] && echo "ro.product.manufacturer=$MANUFACTURER" >> "$out"
  [ -n "$MODEL" ]        && echo "ro.product.model=$MODEL"               >> "$out"
  [ -n "$DEVICE" ]       && echo "ro.product.device=$DEVICE"             >> "$out"
  [ -n "$PRODUCT" ]      && echo "ro.product.name=$PRODUCT"              >> "$out"

  # Board / hardware
  [ -n "$BOARD" ]    && echo "ro.product.board=$BOARD"    >> "$out"
  [ -n "$BOARD" ]    && echo "ro.board.platform=$BOARD"   >> "$out"
  [ -n "$HARDWARE" ] && echo "ro.hardware=$HARDWARE"      >> "$out"

  # Version block
  [ -n "$SDK_INT" ]        && echo "ro.build.version.sdk=$SDK_INT"                        >> "$out"
  [ -n "$RELEASE" ]        && echo "ro.build.version.release=$RELEASE"                    >> "$out"
  [ -n "$RELEASE" ]        && echo "ro.build.version.release_or_codename=$RELEASE"        >> "$out"
  [ -n "$ID" ]             && echo "ro.build.id=$ID"                                      >> "$out"
  [ -n "$ID" ]             && echo "ro.build.display.id=$ID"                              >> "$out"
  [ -n "$INCREMENTAL" ]    && echo "ro.build.version.incremental=$INCREMENTAL"            >> "$out"
  [ -n "$SECURITY_PATCH" ] && echo "ro.build.version.security_patch=$SECURITY_PATCH"      >> "$out"

  # Fingerprint variants
  if [ -n "$FINGERPRINT" ]; then
    echo "ro.build.fingerprint=$FINGERPRINT"        >> "$out"
    echo "ro.build.description=$FINGERPRINT"        >> "$out"
    for P in system vendor odm product bootimage; do
      echo "ro.$P.build.fingerprint=$FINGERPRINT"   >> "$out"
    done
  fi

  # Radio / baseband
  if [ -n "$RADIO" ]; then
    echo "gsm.version.baseband=$RADIO"      >> "$out"
    echo "ro.build.expect.baseband=$RADIO"  >> "$out"
  fi

  # --- Constant safety block (locked bootloader signals + release keys) ---
  local SN
  SN=$(rand_upper_hex 16)
  cat >> "$out" <<EOF
ro.build.type=user
ro.build.tags=release-keys
ro.build.user=android-build
ro.build.host=abfarm-release
ro.build.version.codename=REL
ro.bootloader=unknown
ro.boot.verifiedbootstate=green
ro.boot.veritymode=enforcing
ro.boot.flash.locked=1
ro.boot.vbmeta.device_state=locked
ro.boot.warranty_bit=0
ro.vendor.boot.warranty_bit=0
ro.warranty_bit=0
ro.secure=1
ro.debuggable=0
ro.adb.secure=1
ro.serialno=$SN
ro.boot.serialno=$SN
EOF
}
