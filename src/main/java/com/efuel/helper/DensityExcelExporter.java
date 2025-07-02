package com.efuel.helper;

import com.efuel.response.*;

import jakarta.servlet.http.HttpServletResponse;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.List;

@Service
public class DensityExcelExporter {

	public Boolean exportToExcel(List<DensityDetailsResponse> dataList, HttpServletResponse response)
			throws IOException {

		if (dataList == null || dataList.isEmpty()) {
			return false; // Don't generate
		}
		XSSFWorkbook workbook = new XSSFWorkbook();
		Sheet sheet = workbook.createSheet("Density Details");

		// Define headers
		String[] headers = { "ID", "Store Date", "Fuel Type", "Remark", "Pre Observed Density", "Pre Observed Temp",
				"Pre Density @15°C", "Post Observed Density", "Post Observed Temp", "Post Density @15°C",
				"Receipt Quantity", "Chamber 1", "Chamber 2", "Chamber 3", "Chamber 4", "Density @15°C Per Chalan",
				"Tanker Details (Combined)" };

		// Create header row
		Row headerRow = sheet.createRow(0);
		CellStyle headerStyle = workbook.createCellStyle();
		Font font = workbook.createFont();
		font.setBold(true);
		headerStyle.setFont(font);

		for (int i = 0; i < headers.length; i++) {
			Cell cell = headerRow.createCell(i);
			cell.setCellValue(headers[i]);
			cell.setCellStyle(headerStyle);
		}

		int rowIndex = 1;

		for (DensityDetailsResponse d : dataList) {
			Row row = sheet.createRow(rowIndex++);

			row.createCell(0).setCellValue(d.getId() != null ? d.getId() : 0);
			row.createCell(1).setCellValue(d.getStoreDate() != null ? d.getStoreDate() : "");
			row.createCell(2).setCellValue(d.getFuelType() != null ? d.getFuelType() : "");
			row.createCell(3).setCellValue(d.getRemark() != null ? d.getRemark() : "");

			// Pre Decantation
			PreDecantationDensityCheckResponse pre = d.getPreDecantation();
			row.createCell(4).setCellValue(pre != null ? pre.getObservedDensity() : "");
			row.createCell(5).setCellValue(pre != null ? pre.getObservedTempreture() : "");
			row.createCell(6).setCellValue(pre != null ? pre.getDensityAt15DegCel() : "");

			// Post Decantation
			PostDecantationCheckResponse post = d.getPostDecantation();
			row.createCell(7).setCellValue(post != null ? post.getObservedDensity() : "");
			row.createCell(8).setCellValue(post != null ? post.getObservedTempreture() : "");
			row.createCell(9).setCellValue(post != null ? post.getDensityAt15DegCel() : "");

			// Receipt Details
			ReceiptDetailsResponse receipt = d.getReceiptDetails();
			row.createCell(10).setCellValue(receipt != null ? receipt.getReceiptQuantity() : 0.0);
			row.createCell(11).setCellValue(receipt != null ? receipt.getChamber1() : "");
			row.createCell(12).setCellValue(receipt != null ? receipt.getChamber2() : "");
			row.createCell(13).setCellValue(receipt != null ? receipt.getChamber3() : "");
			row.createCell(14).setCellValue(receipt != null ? receipt.getChamber4() : "");
			row.createCell(15).setCellValue(receipt != null ? receipt.getDensity15DegCelPerChalan() : "");

			// Tanker Details (combined string)
			StringBuilder tankerDetails = new StringBuilder();
			if (d.getTankerDetails() != null && !d.getTankerDetails().isEmpty()) {
				for (TankerDetailsResponse t : d.getTankerDetails()) {
					tankerDetails.append("[").append("Tank: ").append(t.getTankName()).append(", Obs. Density: ")
							.append(t.getObservedDensity()).append(", Obs. Temp: ").append(t.getObservedTemp())
							.append(", @15°C: ").append(t.getDensityAt15degCel()).append("] ");
				}
			}
			row.createCell(16).setCellValue(tankerDetails.toString());
		}

		// Auto-size columns
		for (int i = 0; i < headers.length; i++) {
			sheet.autoSizeColumn(i);
		}

		// Set response headers for Excel download
		response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
		response.setHeader("Content-Disposition", "attachment; filename=density-details.xlsx");
		workbook.write(response.getOutputStream());
		workbook.close();
		return true;
	}
}
