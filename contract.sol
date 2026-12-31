// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract CertificateVerification {
    struct Certificate {
        string studentName;
        string degree;
        uint256 issuedAt;
        bool exists;
        bool revoked;
    }

    address public admin;
    mapping(bytes32 => Certificate) public certificates;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    function issueCertificate(
        bytes32 certHash,
        string calldata studentName,
        string calldata degree
    ) external onlyAdmin {
        require(!certificates[certHash].exists, "Already issued");
        certificates[certHash] = Certificate(studentName, degree, block.timestamp, true, false);
    }

    function revokeCertificate(bytes32 certHash) external onlyAdmin {
        require(certificates[certHash].exists, "Not found");
        certificates[certHash].revoked = true;
    }

    function verifyCertificate(bytes32 certHash)
        external
        view
        returns (bool isValid, string memory studentName, string memory degree)
    {
        Certificate memory cert = certificates[certHash];
        if (!cert.exists || cert.revoked) return (false, "", "");
        return (true, cert.studentName, cert.degree);
    }
}