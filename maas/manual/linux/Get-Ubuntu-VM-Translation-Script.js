// SPDX-FileCopyrightText: Copyright Hewlett Packard Enterprise Development LP

results = [];

/*
 * Update this list with the Ubuntu Virtual Image IDs
 * available in your Morpheus environment.
 *
 * Example:
 * Ubuntu 22.04 -> 112
 * Ubuntu 24.04 -> 209
 * Ubuntu 24.04 Hardened -> 315
 */
var ubuntuImageIds = [
  209
];

if (data && data.instances) {

  for (var i = 0; i < data.instances.length; i++) {

    var vm = data.instances[i];

    var hasLinuxOnly = false;

    if (vm.labels) {
      for (var j = 0; j < vm.labels.length; j++) {
        if (
          vm.labels[j] &&
          vm.labels[j].toLowerCase().trim() === "linuxonly"
        ) {
          hasLinuxOnly = true;
          break;
        }
      }
    }

    var validImage = false;

    if (vm.config) {
      if (
        ubuntuImageIds.indexOf(vm.config.imageId) !== -1 ||
        ubuntuImageIds.indexOf(vm.config.template) !== -1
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
      !hasLinuxOnly
    ) {
      results.push({
        name: vm.name,
        value: vm.id
      });
    }
  }

}