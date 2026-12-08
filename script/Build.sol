// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {BuildScript, GeneratedContract} from "rain-deploy-0.1.56/src/abstract/BuildScript.sol";
import {DeployDeclaration, DeployDependency} from "rain-deploy-0.1.56/src/abstract/RainDeploySuitesBase.sol";
import {CloneFactoryDeploySuites} from "../src/abstract/CloneFactoryDeploySuites.sol";
import {LibRainDeploySnapshot} from "rain-deploy-0.1.56/src/lib/LibRainDeploySnapshot.sol";
import {LibRainDeployZoltuMechanism} from "rain-deploy-0.1.56/src/lib/LibRainDeployZoltuMechanism.sol";

/// @title Build
/// @notice Generates the deploy pins for every contract this repo deploys.
/// `generatedContracts(d)` is the only list, read by every hook below.
///
/// `run()` (what CI regenerates against) rewrites the rolling
/// `src/generated/candidate/` snapshot, the alias lib and the released-suites
/// libs. `cutRelease()` freezes the candidate into `src/generated/<tag>/`
/// first. The frozen snapshots are append-only historical records, never
/// regenerated here.
contract Build is BuildScript, CloneFactoryDeploySuites {
    /// @inheritdoc BuildScript
    function generatedContracts(DeployDeclaration memory)
        internal
        pure
        override
        returns (GeneratedContract[] memory)
    {
        GeneratedContract[] memory contracts = new GeneratedContract[](1);
        contracts[0] = GeneratedContract({
            contractName: "CloneFactory",
            constantPrefix: "CLONE_FACTORY",
            suite: CLONE_FACTORY_SUITE,
            artifactPath: "src/concrete/CloneFactory.sol:CloneFactory",
            dependencies: new DeployDependency[](0),
            mechanismData: LibRainDeployZoltuMechanism.mechanismData(),
            unanchorableReason: ""
        });
        return contracts;
    }

    /// @inheritdoc BuildScript
    function regenerateSnapshots() internal override {
        GeneratedContract[] memory contracts = checkedGeneratedContracts(declaration());
        for (uint256 i = 0; i < contracts.length; i++) {
            LibRainDeploySnapshot.writeSnapshot(
                vm,
                recordRoot(),
                LibRainDeploySnapshot.CANDIDATE,
                contracts[i].contractName,
                vm.getCode(contracts[i].artifactPath),
                contracts[i].dependencies
            );
        }
    }
}
