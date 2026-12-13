#!/usr/bin/env bash
# Phase 1 Level 3 "Permission denied": builds three broken setups in ~/perm-lab.
# Run it, then make each one work using only error messages, ls -l and namei -l.
# Don't read the rest of this file until you've fixed all three.
#
#   bash perm-lab.sh
#   cleanup: sudo rm -rf ~/perm-lab

set -euo pipefail

lab="$HOME/perm-lab"
sudo rm -rf "$lab"
mkdir -p "$lab"/{one,two,three/inner}

# one: a script you can't run
printf '#!/usr/bin/env bash\necho "one works"\n' > "$lab/one/run.sh"
chmod 644 "$lab/one/run.sh"

# two: a config file the script can't read
printf 'greeting=hello\n' > "$lab/two/app.conf"
# shellcheck disable=SC2016  # $greeting must stay literal: it's expanded later, by run.sh
printf '#!/usr/bin/env bash\nsource "%s/two/app.conf" && echo "two works: $greeting"\n' "$lab" > "$lab/two/run.sh"
chmod 755 "$lab/two/run.sh"
sudo chown root:root "$lab/two/app.conf"
sudo chmod 600 "$lab/two/app.conf"

# three: the file is fine, something on the path isn't
printf '#!/usr/bin/env bash\necho "three works"\n' > "$lab/three/inner/run.sh"
chmod 755 "$lab/three/inner/run.sh"
chmod 600 "$lab/three"

cat <<EOF
Lab ready. Make each of these print "... works":
  $lab/one/run.sh
  $lab/two/run.sh
  $lab/three/inner/run.sh
EOF
