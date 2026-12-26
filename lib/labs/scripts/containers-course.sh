# containers-course.sh - the course's exercise files, unpacked by the lab in /root/containers, into
# ~/containers. What is there already is never overwritten.
#   LAB_USER  owns them
home=$(getent passwd "$LAB_USER" | cut -d: -f6)
install -d -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" "$home/containers"
for d in /root/containers/*/; do
    n=$(basename "$d")
    [[ -e $home/containers/$n ]] && continue
    log "~/containers/$n"
    cp -r "$d" "$home/containers/$n"
    chown -R "$LAB_USER:" "$home/containers/$n"
done
