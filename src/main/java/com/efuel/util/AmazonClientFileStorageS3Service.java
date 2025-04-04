package com.efuel.util;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Date;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import com.amazonaws.services.s3.model.AmazonS3Exception;
import com.amazonaws.services.s3.model.CannedAccessControlList;
import com.amazonaws.services.s3.model.DeleteObjectRequest;
import com.amazonaws.services.s3.model.PutObjectRequest;
import com.efuel.constants.EfuelConstants;

import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;

@Service
@Slf4j
public class AmazonClientFileStorageS3Service {
	private AmazonS3 s3client;

	@Value("${amazonProperties.endpointUrl}")
	private String endpointUrl;
	@Value("${amazonProperties.bucketName}")
	private String bucketName;
	@Value("${amazonProperties.accessKey}")
	private String accessKey;
	@Value("${amazonProperties.secretKey}")
	private String secretKey;

	@PostConstruct
	private void initializeAmazon() {
		BasicAWSCredentials basicAWSCredentials = new BasicAWSCredentials(this.accessKey, this.secretKey);

		this.s3client = AmazonS3ClientBuilder.standard()
				.withCredentials(new AWSStaticCredentialsProvider(basicAWSCredentials)).withRegion(Regions.AP_SOUTH_1)
				.build();
	}

	private File convertMultiPartToFile(MultipartFile file) throws IOException {
		File convFile = new File(file.getOriginalFilename());
		FileOutputStream fos = new FileOutputStream(convFile);
		fos.write(file.getBytes());
		fos.close();
		return convFile;
	}

	private String generateFileName(MultipartFile multiPart, String grnNumber) {
		return grnNumber + "_" + new Date().getTime() + "-" + multiPart.getOriginalFilename().replace(" ", "_");
	}

	private void uploadFileTos3bucket(String bucketNameWithPath, String fileName, File file) {

		s3client.putObject(new PutObjectRequest(bucketNameWithPath, fileName, file)
				.withCannedAcl(CannedAccessControlList.PublicRead));
	}

	public String uploadFile(MultipartFile multipartFile, String fileType, String grnNumber) {
		String fileName = "";
		System.out.println("S3.........I am called to upload file..");
		try {
			File file = convertMultiPartToFile(multipartFile);
			fileName = generateFileName(multipartFile, grnNumber);
			String bucketNameFolder = selectS3BucketFolderName(grnNumber, fileType);

			if (!s3client.doesBucketExist(this.bucketName)) {
				s3client.createBucket(this.bucketName);
			}
			uploadFileTos3bucket(this.bucketName.concat(bucketNameFolder), fileName, file);
			System.out.println("Profile picture uploaded successfully with fileName=" + fileName);
			System.out.println("S3.........I am called to upload file. and is success.............");
			
			file.delete();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fileName;
	}

	public byte[] downloadImage(String grnNumber, String imageName, String fileType) {
		try {
			String imagePathBucket = selectS3BucketFolderName(grnNumber, fileType);
			if (s3client.doesBucketExist(bucketName)) {
				if (s3client.doesObjectExist(bucketName + imagePathBucket, imageName)) {
					InputStream inputStreamForImage = this.s3client
							.getObject(bucketName.concat(imagePathBucket), imageName).getObjectContent();
					if (inputStreamForImage != null) {
						return inputStreamForImage.readAllBytes();
					} else {
						log.info("No such file found to view with name={} in the bucket={}", imageName,
								imagePathBucket);
						return null;
					}
				} else {
					log.info("No such file found to view with name={} in the bucket={}", imageName, imagePathBucket);
					// ObjectListing objectListing = s3client.listObjects(bucketName);
					// objectListing.getObjectSummaries().stream().map(S3ObjectSummary::getKey)
					// .collect(Collectors.toList()).forEach(System.out::println);
					return null;
				}
			} else {
				log.debug("No such s3 bucket exists with name={}", bucketName.concat(imagePathBucket));
				return null;
			}

		} catch (IOException e) {
			log.error(e.getLocalizedMessage());
		}
		return null;

	}

	public String selectS3BucketFolderName(String grnNumber, String fileType) {
		String folderName = EfuelConstants.S3_BUCKET_EFUEL_UPLOAD_PATH;
		
		if (EfuelConstants.IMAGE_TYPE_PROFILE.equalsIgnoreCase(fileType)) {
			folderName = EfuelConstants.S3_BUCKET_PROFILE_UPLOAD_PATH;
		} else if (EfuelConstants.IMAGE_TYPE_EFUEL.equalsIgnoreCase(fileType)) {
			folderName = EfuelConstants.S3_BUCKET_EFUEL_UPLOAD_PATH;
		} else {
			folderName = EfuelConstants.S3_BUCKET_EFUEL_UPLOAD_PATH;
		}
		return folderName;
	}

	public String deleteFileFromS3Bucket(String bucketNameWithPath, String fileName) {
		// String fileName = fileUrl.substring(fileUrl.lastIndexOf("/") + 1);
		try {
			if (s3client.doesObjectExist(bucketNameWithPath, fileName)) {
				s3client.deleteObject(new DeleteObjectRequest(bucketNameWithPath + "/", fileName));
				return "Successfully deleted";
			} else {
				return "No file found to delete with filename=" + fileName + " in bucket=" + bucketNameWithPath;
			}
		} catch (AmazonS3Exception e) {
			e.getMessage();
		}
		return fileName;
	}

	public void deleteExistingFileFromS3Bucket(String fileName, String grnNumber, String type) {
		deleteFileFromS3Bucket(selectS3BucketFolderName(grnNumber, type), fileName);
	}
}
