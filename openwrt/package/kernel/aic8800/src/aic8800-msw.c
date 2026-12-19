/* SPDX-License-Identifier: GPL-2.0-only */
/*
 * aic8800-msw — AIC8800D80 dongle MSC mode-switch tool.
 *
 * The LGX/Pandora-class AIC8800D80 dongle (USB 1111:1111, SCSI "LGX WIFI6")
 * enumerates as a USB mass-storage CD-ROM until it receives a 16-byte vendor
 * SCSI command (FD 00..00 F2), after which it re-enumerates as a69c:8d80
 * (firmware-load mode). SCSI eject does NOT switch these devices (verified
 * on the bench 2026-12-19: eject alone left 1111:1111 in place); the 6-byte
 * truncated form of the vendor command is also ignored by the device.
 *
 * The command is sent via SG_IO on the block device (kernel wraps it into
 * the USB BOT CBW). Self-contained structs — the OpenWrt target toolchain
 * does not ship <scsi/sg.h>.
 *
 * Usage: aic8800-msw [dev] [f2|f3f2]   (default: /dev/sda f2)
 *   f2    = single FD..F2 (proven on this dongle; aicswitch/lorek123 route)
 *   f3f2  = FD..F3 then FD..F2 (shenmintao route, bcdDevice=10.01 variants)
 */
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/ioctl.h>

#define SG_IO 0x2285
#define SG_DXFER_NONE (-1)

typedef struct sg_io_hdr {
	int interface_id;
	int dxfer_direction;
	unsigned char cmd_len;
	unsigned char mx_sb_len;
	unsigned short int iovec_count;
	unsigned int dxfer_len;
	void *dxferp;
	unsigned char *cmdp;
	unsigned char *sbp;
	unsigned int timeout;
	unsigned int flags;
	int pack_id;
	void *usr_ptr;
	unsigned char status;
	unsigned char masked_status;
	unsigned char msg_status;
	unsigned char sb_len_wr;
	unsigned short int host_status;
	unsigned short int driver_status;
	int resid;
	unsigned int duration;
	unsigned int info;
} sg_io_hdr_t;

static int send_cdb16(int fd, unsigned char sub)
{
	unsigned char sb[32];
	unsigned char cdb[16];
	sg_io_hdr_t h;
	int r;

	memset(sb, 0, sizeof(sb));
	memset(cdb, 0, sizeof(cdb));
	cdb[0] = 0xFD;
	cdb[15] = sub;
	memset(&h, 0, sizeof(h));
	h.interface_id = 'S';
	h.dxfer_direction = SG_DXFER_NONE;
	h.cmd_len = 16;
	h.mx_sb_len = sizeof(sb);
	h.cmdp = cdb;
	h.sbp = sb;
	h.timeout = 5000;
	r = ioctl(fd, SG_IO, &h);
	printf("cdb FD..%02x -> rc=%d status=%02x host=%02x drv=%02x\n",
	       sub, r, h.status, h.host_status, h.driver_status);
	fflush(stdout);
	return r;
}

int main(int argc, char **argv)
{
	const char *dev = argc > 1 ? argv[1] : "/dev/sda";
	const char *what = argc > 2 ? argv[2] : "f2";
	int fd, rc = 0;

	fd = open(dev, O_RDONLY | O_NONBLOCK);
	if (fd < 0) {
		perror("open");
		return 1;
	}
	if (!strcmp(what, "f3f2")) {
		if (send_cdb16(fd, 0xF3))
			rc = 1;
		usleep(500000);
		if (send_cdb16(fd, 0xF2))
			rc = 1;
	} else {
		if (send_cdb16(fd, 0xF2))
			rc = 1;
	}
	close(fd);
	return rc;
}
