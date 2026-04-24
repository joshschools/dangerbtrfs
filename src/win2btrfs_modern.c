/* win2btrfs fork — mount-time trace for superblock features vs upstream Linux.
 * Keeps parity comments with include/uapi/linux/btrfs.h where useful. */

#include "btrfs_drv.h"

void Win2BtrfsTraceSuperModernity(_In_ device_extension* Vcb) {
    uint64_t ic;
    uint64_t cr;

    if (!Vcb)
        return;

    ic = Vcb->superblock.incompat_flags;
    cr = Vcb->superblock.compat_ro_flags;

    TRACE("win2btrfs: super gen=%I64u incompat=%016I64x compat_ro=%016I64x csum_type=%u\n",
          Vcb->superblock.generation, ic, cr, Vcb->superblock.csum_type);

    if (cr & BTRFS_COMPAT_RO_FLAGS_BLOCK_GROUP_TREE)
        TRACE("win2btrfs: block-group-tree (Linux 6.1+, default mkfs in btrfs-progs 6.19+)\n");

    if (ic & BTRFS_INCOMPAT_FLAGS_METADATA_UUID)
        TRACE("win2btrfs: metadata_uuid (Linux 5.0+)\n");

    if (ic & BTRFS_INCOMPAT_FLAGS_NO_HOLES)
        TRACE("win2btrfs: no_holes (typical modern mkfs)\n");

    if (ic & BTRFS_INCOMPAT_FLAGS_REMAP_TREE)
        WARN("win2btrfs: REMAP_TREE set — not supported yet; mount should have failed earlier\n");

    if (ic & (BTRFS_INCOMPAT_FLAGS_ZONED | BTRFS_INCOMPAT_FLAGS_EXTENT_TREE_V2 |
               BTRFS_INCOMPAT_FLAGS_RAID_STRIPE_TREE | BTRFS_INCOMPAT_FLAGS_SIMPLE_QUOTA))
        WARN("win2btrfs: unexpected experimental incompat bits after whitelist (zoned/extent_v2/stripe_tree/simple_quota)\n");
}
