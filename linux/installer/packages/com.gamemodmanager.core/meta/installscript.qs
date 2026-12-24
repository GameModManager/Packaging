// Adds the menu entry and removes it again on uninstall. The data/ payload is
// the portable layout; gamemodmanager.sh is the entry point (it picks bundled or
// system Qt).
function Component() {}

Component.prototype.createOperations = function () {
    component.createOperations();
    if (systemInfo.kernelType !== "linux")
        return;
    component.addOperation("CreateDesktopEntry",
        "gamemodmanager.desktop",
        "Type=Application\n" +
        "Name=GameModManager\n" +
        "Comment=Mod manager\n" +
        "Exec=" + installer.value("TargetDir") + "/gamemodmanager.sh\n" +
        "Terminal=false\n" +
        "Categories=Game;Utility;\n");
};
