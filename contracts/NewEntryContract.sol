// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title HalalBatchTracker
 * @notice A simple smart contract to store and track Halal meat batch records 
 * immutably on the blockchain, linked to data submitted via the Flutter app.
 */
contract HalalBatchTracker {
    // --- 1. DATA STRUCTURE (Mirrors Flutter Form Data) ---
    struct BatchRecord {
        string productName;
        string batchNumber;          // The unique ID (e.g., #YYYYMM-XXX)
        uint256 productWeight;       // Stored as an integer (for easy math/storage)
        string unit;                 // e.g., "Kilogram" or "Unit"
        string slaughterHouse;
        string certificationBody;
        string dateOfSlaughter;      // Stored as formatted string (e.g., "DD MMM YYYY")
        uint256 timestamp;           // Timestamp of when the record was added to the blockchain
        address addedBy;             // Address of the entity adding the record (for traceability)
    }

    // --- 2. STATE VARIABLES ---
    // Mapping from a unique batch number (string) to its corresponding BatchRecord struct
    mapping(string => BatchRecord) private batchRecords;

    // Mapping to track if a batch number already exists
    mapping(string => bool) private batchExists;

    // --- 3. EVENTS (For off-chain indexers and application UI updates) ---
    event BatchAdded(
        string indexed batchNumber,
        string productName,
        address indexed addedBy,
        uint256 timestamp
    );

    // --- 4. FUNCTIONS ---

    /**
     * @notice Adds a new, unique batch record to the blockchain.
     * @param _productName The name of the product (e.g., Beef/Loin).
     * @param _batchNumber The auto-generated unique batch number (e.g., #202512-123).
     * @param _productWeight The weight of the product.
     * @param _unit The unit of measurement (e.g., Kilogram).
     * @param _slaughterHouse The name or ID of the slaughter house.
     * @param _certificationBody The name of the Halal Certifier.
     * @param _dateOfSlaughter The date of slaughter (e.g., "16 Dec 2025").
     */
    function addBatch(
        string memory _productName,
        string memory _batchNumber,
        uint256 _productWeight, // Use uint256 for Solidity numbers
        string memory _unit,
        string memory _slaughterHouse,
        string memory _certificationBody,
        string memory _dateOfSlaughter
    ) public {
        // Require statement to prevent duplicate batch numbers
        require(!batchExists[_batchNumber], "Batch number already exists.");

        // Create the new BatchRecord
        batchRecords[_batchNumber] = BatchRecord({
            productName: _productName,
            batchNumber: _batchNumber,
            productWeight: _productWeight,
            unit: _unit,
            slaughterHouse: _slaughterHouse,
            certificationBody: _certificationBody,
            dateOfSlaughter: _dateOfSlaughter,
            timestamp: block.timestamp,
            addedBy: msg.sender
        });

        // Mark the batch as existing
        batchExists[_batchNumber] = true;

        // Emit an event for off-chain listeners
        emit BatchAdded(_batchNumber, _productName, msg.sender, block.timestamp);
    }

    /**
     * @notice Retrieves the full details of a batch record using its unique batch number.
     * @param _batchNumber The unique ID of the batch record.
     * @return productName The product name (e.g., Beef/Loin).
     * @return batchNumber The unique auto-generated batch ID.
     * @return productWeight The product weight in the specified unit.
     * @return unit The unit of measurement (e.g., Kilogram).
     * @return slaughterHouse The name or ID of the slaughter house.
     * @return certificationBody The name of the Halal Certifier.
     * @return dateOfSlaughter The date the animal was slaughtered.
     * @return timestamp The time the record was added to the blockchain.
     * @return addedBy The address that submitted the record.
     */
    function getBatchDetails(string memory _batchNumber)
        public
        view
        returns (
            string memory productName,
            string memory batchNumber,
            uint256 productWeight,
            string memory unit,
            string memory slaughterHouse,
            string memory certificationBody,
            string memory dateOfSlaughter,
            uint256 timestamp,
            address addedBy
        )
    {
        // Check if the batch number exists before attempting retrieval
        require(batchExists[_batchNumber], "Batch not found.");

        BatchRecord storage record = batchRecords[_batchNumber];

        return (
            record.productName,
            record.batchNumber,
            record.productWeight,
            record.unit,
            record.slaughterHouse,
            record.certificationBody,
            record.dateOfSlaughter,
            record.timestamp,
            record.addedBy
        );
    }
}