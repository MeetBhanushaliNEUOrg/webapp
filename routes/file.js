const express = require('express');
const router = express.Router();
const multer = require('multer');
const { S3Client, PutObjectCommand, GetObjectCommand, DeleteObjectCommand } = require('@aws-sdk/client-s3');
const { v4: uuidv4 } = require('uuid');
const File = require('../models/file');

// Configure multer for memory storage
const storage = multer.memoryStorage();
const upload = multer({ storage: storage });

// Initialize S3 client - will use IAM role automatically in EC2
const s3Client = new S3Client({ region: process.env.AWS_REGION || 'us-east-1' });
const bucketName = process.env.S3_BUCKET;

// POST /v1/file - Upload a file
router.post('/', upload.single('file'), async (req, res) => {
  if (!req.file) {
    return res.status(400).end();
  }

  try {
    const file = req.file;
    const fileId = uuidv4();
    const key = `${fileId}-${file.originalname}`;
    // Upload to S3
    const command = new PutObjectCommand({
      Bucket: bucketName,
      Key: key,
      Body: file.buffer,
      ContentType: file.mimetype,
      Metadata: {
        fileName: file.originalname,
        fileId: fileId
      }
    });

    await s3Client.send(command);

    // Save metadata to database
    const fileRecord = await File.create({
      id: fileId,
      file_name: file.originalname,
      s3_object_key: key,
      size: file.size,
      file_type: file.mimetype
    });

    res.status(201).json({
      id: fileRecord.id,
      file_name: fileRecord.file_name,
      file_type: fileRecord.file_type,
      size: fileRecord.size,
      created_date: fileRecord.created_date
    });
  } catch (error) {
    console.error('Error uploading file:', error);
    res.status(500).end();
  }
});

// GET /v1/file/{id} - Get file by ID
router.get('/:id', async (req, res) => {
  try {
    const fileId = req.params.id;

    // Get file metadata from database
    const fileRecord = await File.findByPk(fileId);

    if (!fileRecord) {
      return res.status(404).end();
    }

    // Return file metadata with S3 path
    res.status(200).json({
      id: fileRecord.id,
      file_name: fileRecord.file_name,
      s3_object_key: fileRecord.s3_object_key,
      size: fileRecord.size,
      file_type: fileRecord.file_type,
      created_date: fileRecord.created_date,
      s3_path: `s3://${bucketName}/${fileRecord.s3_object_key}`
    });
  } catch (error) {
    console.error('Error retrieving file:', error);
    res.status(500).end();
  }
});
 
// DELETE /v1/file/{id} - Delete file by ID
router.delete('/:id', async (req, res) => {
  try {
    const fileId = req.params.id;
   
    // Get file metadata from database
    const fileRecord = await File.findByPk(fileId);
   
    if (!fileRecord) {
      return res.status(404).end();
    }
 
    // Delete from S3
    const command = new DeleteObjectCommand({
      Bucket: bucketName,
      Key: fileRecord.s3_object_key
    });
   
    await s3Client.send(command);
   
    // Delete from database
    await fileRecord.destroy();
   
    res.status(204).end();
  } catch (error) {
    console.error('Error deleting file:', error);
    res.status(500).end();
  }
});
 
module.exports = router;