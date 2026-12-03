# 10 – Lessons Learned

1. **Inventory enrollment types first.** Whether a device was enrolled via ADE or manually decides the whole migration method. I found out on the first real migration; it should have been a column in the initial device export.

2. **ABM is the source of truth for where a device enrolls.** Wiping a device in the old MDM "to start fresh" just sends it back to the old MDM if ABM wasn't changed first.

3. **The deadline is the migration.** Assigning a device to a new server *without* a deadline only takes effect at the next reset. No deadline, no prompt.

4. **Move the VPP token last-minute, then move fast.** The old MDM stops updating apps the moment the token moves.

5. **Device groups, not user groups.** Converting the macOS group to a dynamic device group removed a whole class of "forgot to add the user" problems.

6. **License early.** Fresh licenses need time to propagate before enrollment works.

7. **Assign before you power on.** An ADE device must be synced *and* have an enrollment profile before Setup Assistant starts.

8. **Uninstall, wait, then delete.** Deleting an app in Intune also deletes its uninstall instruction.

9. **Know the difference between Wipe, Retire and Delete.** Wipe = factory reset; Retire = remove management, keep personal data; Delete = only remove the record.

10. **Some issues are outside Intune.** Carrier-restricted apps, retired vendor apps (Microsoft Lists mobile) and missing Apple Accounts for in-app purchases are solved with process, not policy.

11. **Secrets don't belong in screenshots.** A FileVault recovery key ended up in a support screenshot; it was rotated immediately. Redact before sharing.

12. **Remote admin passwords are a trap.** macOS hides password dialogs from remote tools by design. Plan for managed local admin accounts and MDM scripts instead.

13. **Document as you go.** A running project doc with decisions, lessons and open items made it possible to hand parts of the work to a colleague.
