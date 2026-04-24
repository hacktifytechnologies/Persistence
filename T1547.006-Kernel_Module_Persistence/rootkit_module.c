
/*
 * T1547.006 Challenge – Benign Demonstration LKM (Kernel Module Persistence)
 * Creates /proc/persistence_demo entry when loaded; removes it on unload.
 * Compile: make -C /lib/modules/$(uname -r)/build M=$(pwd) modules
 * Load:    insmod rootkit_module.ko
 * Unload:  rmmod rootkit_module
 *
 * NOTE: Educational demonstration only. In real attacks, LKMs hide files,
 * processes, and network connections. This module only reads a flag file.
 */
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/uaccess.h>
#include <linux/fs.h>

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Hacktify-Training");
MODULE_DESCRIPTION("T1547.006 Persistence Demo Module");

static struct proc_dir_entry *proc_entry;

static int show_flag(struct seq_file *m, void *v) {
    seq_printf(m, "Module loaded — persistence established.\n");
    seq_printf(m, "Run: cat /root/.flags/flag.txt (requires root)\n");
    return 0;
}
static int open_flag(struct inode *inode, struct file *file) {
    return single_open(file, show_flag, NULL);
}
static const struct proc_ops fops = {
    .proc_open    = open_flag,
    .proc_read    = seq_read,
    .proc_lseek   = seq_lseek,
    .proc_release = single_release,
};
static int __init lkm_init(void) {
    proc_entry = proc_create("persistence_demo", 0444, NULL, &fops);
    printk(KERN_INFO "persistence_demo: module loaded\n");
    return 0;
}
static void __exit lkm_exit(void) {
    proc_remove(proc_entry);
    printk(KERN_INFO "persistence_demo: module unloaded\n");
}
module_init(lkm_init);
module_exit(lkm_exit);
