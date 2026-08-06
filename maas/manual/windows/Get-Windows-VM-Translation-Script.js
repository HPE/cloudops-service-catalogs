// SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP

results = [];

/*
 * Update this list with the Windows Virtual Image IDs
 * available in your Morpheus environment.
 *
 * Example:
 * Windows Server 2019 -> 198
 * Windows Server 2022 -> 211
 * Windows Server 2025 -> 325
 */
var windowsImageIds = [
  211
];

if (data && data.instances) {

  for (var i = 0; i < data.instances.length; i++) {

    var vm = data.instances[i];

    var hasOnlyWindows = false;

    if (vm.labels) {
      for (var j = 0; j < vm.labels.length; j++) {
        if (
          vm.labels[j] &&
          vm.labels[j].toLowerCase().trim() === "windowsonly"
        ) {
          hasOnlyWindows = true;
          break;
        }
      }
    }

    var validImage = false;

    if (vm.config) {
      if (
        windowsImageIds.indexOf(vm.config.imageId) !== -1 ||
        windowsImageIds.indexOf(vm.config.template) !== -1
      ) {
        validImage = true;
      }
    }

    if (
      vm.status &&
      vm.status.toLowerCase() === "running" &&
      vm.cloud &&
      vm.cloud.id == input.cloudid &&
      validImage &&
      !hasOnlyWindows
    ) {
      results.push({
        name: vm.name,
        value: vm.id
      });
    }
  }

}