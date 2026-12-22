<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
	<title>Stock Sales &amp; Purchase</title>
	<link rel="stylesheet" type="text/css" href="css/main3.css" />
	<link rel="stylesheet" type="text/css" href="css/chosen.css" />
	<link rel="stylesheet" type="text/css" href="css/jquery-ui-1.10.3.custom.min.css">
	<style>
		.sale {color:#FF00FF; line-height:16px;}
		.purch {color:#0000FF; line-height:16px;}
		.group {font-size:24px; font-weight:bold}
		.priceErr {background:#FC0}
		.stkErr {font-size:16px; font-weight:bold; background:#FC0}
		.stkOK {font-size:16px; font-weight:bold}
		.footnote {font-size:11px}
		.tiny {font-size:9px}
		.sod_status {background-color:#9CF; padding:2px; margin:2px; height:20px}
		@media print {
			.no-print {display: none !important;}
		}
		.product-line {page-break-inside:avoid;}
	</style>
	<script src="scripts/jquery-1.11.1.min.js"></script>
	<script src="scripts/jquery-ui-1.10.3.custom.min.js"></script>
	<script src="scripts/chosen.jquery.js" type="text/javascript"></script>
	<script type="text/javascript">
		$(document).ready(function() {
			var isEditingOpenStock = false;
			$(".srchStatus").chosen({width: "300px"});
			$('.openstock').click(function(event) {
				if (!isEditingOpenStock) {
					var value = $(this).text().trim();
					$(this).data('original-value', value);
					var prodID = $(this).attr("data-id");
					var htmlStr = "<input type='text' size='3' value='" + value + "' class='openstock_input' data-id='" + prodID + "'>";
					$(this).html(htmlStr);
					$(this).find('.openstock_input').focus();
				}
				isEditingOpenStock = true;
			});
		function getNumber(value) {
			return parseFloat(String(value).replace(/,/g, '')) || 0;
		}
		$(document).on('click', '.openstock', function() {
		
			if ($(this).find('.openstock_input').length) {
				return;
			}
		
			var value = $(this).text().trim();
			$(this).data('original-value', value);
		
			var prodID = $(this).attr('data-id');
		
			$(this).html(
				"<input type='text' size='3' value='" +
				value +
				"' class='openstock_input' data-id='" +
				prodID +
				"'>"
			);
		
			$(this).find('.openstock_input').focus().select();
		});

		$(document).on('blur', '.openstock_input', function() {
		
			var input = $(this);
			var value = $.trim(input.val());
			var prodID = input.attr('data-id');
			var cell = input.closest('.openstock');
			var originalValue = cell.data('original-value');
		
			if (value === '' || !$.isNumeric(value)) {
				cell.text(originalValue);
				return;
			}
		
			$.ajax({
				type: 'POST',
				url: 'saveProductStockLevel.cfm',
				data: {
					stockLevel: value,
					prodID: prodID,
					countDate: $('input[name="srchDateFrom"]').val()
				},
		
				success: function(data) {
		
					var savedValue = parseFloat(value);
		
					cell.text(savedValue);
		
					recalculateStockRow(cell.closest('tr'));
				},
		
				error: function() {
					alert('Unable to save opening stock. Please try again.');
					cell.text(originalValue);
				}
			});
		});
			$('.datepicker').datepicker({dateFormat: "yy-mm-dd",changeMonth: true,changeYear: true,showButtonPanel: true, minDate: new Date(2018, 10 - 1, 29)});
			$('.sod_status').click(function(event) {
				var value = $(this).html();
				var prodID = $(this).attr("data-id");
				var cell = $(this);
				$.ajax({
					type: "POST",
					url: "saveProductStatus.cfm",
					data: {"status": value, "prodID": prodID},
					success: function(data) {
						cell.html(data.trim());
						cell.css("color",'red');
						cell.css("font-weight",'bold');
					}
				});
			});
			function recalculateStockRow(row) {
			
				var stock = parseFloat(row.find('.openstock').text()) || 0;
			
				var salesBFwd = parseFloat(row.attr('data-sales-bfwd')) || 0;
				var purchBFwd = parseFloat(row.attr('data-purch-bfwd')) || 0;
				var salesTotal = parseFloat(row.attr('data-sales-total')) || 0;
				var purchTotal = parseFloat(row.attr('data-purch-total')) || 0;
			
				var retailPrice = parseFloat(row.attr('data-retail-price')) || 0;
				var unitTrade = parseFloat(row.attr('data-unit-trade')) || 0;
				var vatRate = parseFloat(row.attr('data-vat-rate')) || 0;
			
				// Recalculate opening stock
				var openingStock = stock + purchBFwd - salesBFwd;
			
				// Recalculate overall purchase total
				var overallPurch = stock + purchBFwd + purchTotal;
			
				// Recalculate closing stock
				var closeStock = openingStock + purchTotal - salesTotal;
			
				// Recalculate financial values
				var retailValue = closeStock * retailPrice;
				var tradeValue = closeStock * unitTrade * (1 + (vatRate / 100));
			
				// Update the row
				row.find('.opening-bfwd').text(openingStock);
			
				row.find('.overall-purch').text(overallPurch);
			
				row.find('.close-stock')
					.text(closeStock)
					.toggleClass('stkErr', closeStock < 0)
					.toggleClass('stkOK', closeStock >= 0);
			
				row.find('.retail-value').text(retailValue.toFixed(2));
				row.find('.trade-value').text(tradeValue.toFixed(2));
			
				// Update category and grand totals
				recalculateTotals();
			}
			function recalculateTotals() {
			
				var grandStock = 0;
				var grandRetail = 0;
				var grandTrade = 0;
			
				// Recalculate each category
				$('.category-total').each(function() {
			
					var categoryRow = $(this);
					var categoryID = categoryRow.attr('data-category-id');
			
					var categoryStock = 0;
					var categoryRetail = 0;
					var categoryTrade = 0;
			
					$('.product-line').filter(function() {
						return $(this).attr('data-category-id') == categoryID;
					}).each(function() {
			
						var row = $(this);
			
						categoryStock += getNumber(row.find('.close-stock').text());
						categoryRetail += getNumber(row.find('.retail-value').text());
						categoryTrade += getNumber(row.find('.trade-value').text());
					});
			
					var profit = categoryRetail - categoryTrade;
					var por = categoryRetail != 0 ? (profit / categoryRetail) * 100 : 0;
			
					categoryRow.find('.cat-stock').text(categoryStock);
					categoryRow.find('.cat-retail').text(categoryRetail.toFixed(2));
					categoryRow.find('.cat-trade').text(categoryTrade.toFixed(2));
					categoryRow.find('.cat-profit').text(profit.toFixed(2));
					categoryRow.find('.cat-por').text(por.toFixed(2) + '%');
			
				});
			
				// Recalculate grand totals from all product rows
				$('.product-line').each(function() {
			
					var row = $(this);
			
					grandStock += getNumber(row.find('.close-stock').text());
					grandRetail += getNumber(row.find('.retail-value').text());
					grandTrade += getNumber(row.find('.trade-value').text());
				});
			
				var grandProfit = grandRetail - grandTrade;
				var grandPOR = grandRetail != 0 ? (grandProfit / grandRetail) * 100 : 0;
			
				var grandRow = $('#grand-total-row');
			
				grandRow.find('.grand-stock').text(grandStock);
				grandRow.find('.grand-retail').text(grandRetail.toFixed(2));
				grandRow.find('.grand-trade').text(grandTrade.toFixed(2));
				grandRow.find('.grand-profit').text(grandProfit.toFixed(2));
				grandRow.find('.grand-por').text(grandPOR.toFixed(2) + '%');
			}
		});
	</script>
</head>

<cfsetting requesttimeout="900">
<cfparam name="theYear" default="#Year(now())#">
<cfparam name="group" default="0">
<cfparam name="category" default="0">
<cfparam name="srchDateFrom" default="#DateFormat(CreateDate(Year(now()),1,1),'yyyy-mm-dd')#">
<cfparam name="srchDateTo" default="#DateFormat(Now(),'yyyy-mm-dd')#">
<cfparam name="srchStatus" default="">
<cfparam name="srchCloseStock" default="">
<cfif IsDate(srchDateFrom) AND IsDate(srchDateTo)>
	<cfset timespan = DateDiff("d",srchDateFrom,srchDateTo)>
	<cfif timespan lt 180>
		<cfset dateFrom = DateAdd("d",-180,Now())>
		<cfset srchDateFrom = DateFormat(CreateDate(Year(dateFrom),Month(dateFrom),1),'yyyy-mm-dd')>
		<cfparam name="srchDateFrom" default="#srchDateFrom#">
	</cfif>
</cfif>

<cfobject component="code/sales" name="sales">
<cfset parms={}>
<cfset parms.datasource=application.site.datasource1>
<cfset parms.grpID=group>
<cfset parms.catID=category>
<cfset parms.rptYear=theYear>
<cfset parms.srchDateFrom = srchDateFrom>
<cfset parms.srchDateTo = srchDateTo>
<cfset parms.srchStatus = srchStatus>
<cfset parms.srchCloseStock = srchCloseStock>
	
<cfset groups = sales.LoadGroups(parms)>
<cfset prodStatusTitles = "active,inactive,donotbuy">

<body>
<cfoutput>
	<div class="no-print">
		<form method="post" enctype="multipart/form-data">
		<div class="module no-print">
			<table border="0">
				<tr>
					<td><b>Product Group:</b></td>
					<td>
						<select name="group" id="group">
							<option value="">Select group...</option>
							<cfloop query="groups.ProductGroups">
							<option value="#pgID#"<cfif parms.grpID eq pgID> selected</cfif>>#pgTitle#</option>
							</cfloop>
						</select>
					</td>
				</tr>
				<tr>
					<td><b>Date From * </b></td>
					<td>
						<input type="text" id="srchDateFrom" name="srchDateFrom" value="#srchDateFrom#" class="datepicker" />
					</td>
				</tr>
				<tr>
					<td><b>Date To</b></td>
					<td>
						<input type="text" id="srchDateTo" name="srchDateTo" value="#srchDateTo#" class="datepicker" />
					</td>
				</tr>
				<tr>
					<td><b>Stock Status</b></td>
					<td>
						<select name="srchStatus" class="srchStatus" multiple="multiple" data-placeholder="Select...(optional)">
							<cfloop list="#prodStatusTitles#" index="i" delimiters=",">
								<option value="#i#"<cfif ListFind(srchStatus,i)> selected="selected"</cfif>>#i#</option>
							</cfloop>
						</select>									
					</td>
				</tr>
				<tr>
					<td><b>Ignore Zero Stock</b></td>
					<td>
						<input type="checkbox" name="srchCloseStock" value="1" <cfif StructKeyExists(form,"srchCloseStock")>checked</cfif> />
					</td>
				</tr>
				<tr>
					<td colspan="2"><input type="submit" name="btnGo" value="Go"></td>
				</tr>
				<tr>
					<td colspan="2">* This date will be used to as the opening stock date.<br />If no date is specified, the current date will be used.</td>
				</tr>
			</table>
		</div>			
		</form>
	</div>

	<cfif group neq 0>
   		<!---<cfdump var="#parms#" label="parms" expand="false">--->
		<cfset products = sales.selectProducts(parms)>
		<!---<cfdump var="#products#" label="products" expand="false">--->
		<table class="tableList" border="1">
			<cfif StructKeyExists(form,"srchShowQuery")>
				<tr>
					<td colspan="26">#ParagraphFormat(products.productListResult.sql)#</td>
				</tr>
			</cfif>
			<tr>
				<th colspan="4">Stock Movement Report</th>
				<th colspan="22" align="left">as at: #LSDateFormat(now(),"dd-mmm-yyyy")# #LSTimeFormat(now(),'HH:MM')#</th>
			</tr>
			<tr>
				<th width="60">Product<br />Code</th>
				<th>ID</th>
				<th>Description</th>
				<th>Size</th>
				<th width="26">Open<br />Stock</th>
				<th width="26">S<br />P</th>
				<th width="26">BFwd</th>
				<th width="26" align="right">Jan</th>
				<th width="26" align="right">Feb</th>
				<th width="26" align="right">Mar</th>
				<th width="26" align="right">Apr</th>
				<th width="26" align="right">May</th>
				<th width="26" align="right">Jun</th>
				<th width="26" align="right">Jul</th>
				<th width="26" align="right">Aug</th>
				<th width="26" align="right">Sep</th>
				<th width="26" align="right">Oct</th>
				<th width="26" align="right">Nov</th>
				<th width="26" align="right">Dec</th>
				<th width="26" align="right">Year<br />Total</th>
				<th width="26" align="center">Overall<br />Total</th>
				<th width="26" align="center">Close<br />Stock</th>
				<th width="26" align="right">Retail<br />Value</th>
				<th width="26" align="right">Gross<br />Trade</th>
				<th width="26" align="right">Shop</th>
				<th width="26" align="right">Store</th>
			</tr>
			<cfset categoryID = 0>
			<cfset groupID = 0>
			<cfset recCount = 0>
			<cfset catCount = 0>
			<cfset categoryTotal = 0>
			<cfset retailTotal = 0>
			<cfset retailGrandTotal = 0>
			<cfset tradeTotal = 0>
			<cfset tradeGrandTotal = 0>
			<cfset POR = 0>
			<cfloop query="products.productList">
				<cfset recCount++>
				<cfif groupID neq pgID>
					<tr>
						<th colspan="26"><span class="group">#pgTitle#</span></th>
					</tr>
					<cfset groupID = pgID>
				</cfif>
				<cfif categoryID neq pcatID>
					<cfif categoryTotal neq 0>
						 <tr class="category-total" data-category-id="#categoryID#">
							<td colspan="2" align="right">#catCount# records.</td>
							<td colspan="19" align="right">Category Total</td>
							<td align="right" class="cat-stock"><strong>#categoryTotal#</strong></td>
							<td align="right" class="cat-retail"><strong>#DecimalFormat(retailTotal)#</strong></td>
							<td align="right" class="cat-trade"><strong>#DecimalFormat(tradeTotal)#</strong></td>
							<cfset profit = retailTotal - tradeTotal>
							<cfset POR = 0>
							<cfif retailTotal neq 0>
								<cfset POR = (profit / retailTotal) * 100>
							</cfif>
							<td align="right" class="cat-profit"><strong>#DecimalFormat(profit)#</strong></td>
							<td align="right" class="cat-por"><strong>#DecimalFormat(POR)#%</strong></td>
						</tr>
						<cfset retailGrandTotal += retailTotal>
						<cfset tradeGrandTotal += tradeTotal>
						<cfset categoryTotal = 0>
						<cfset retailTotal = 0>
						<cfset tradeTotal = 0>
						<cfset catCount = 0>
					</cfif>
					<tr>
						<th colspan="26">#pcatTitle#</th>
					</tr>
					<cfset categoryID = pcatID>
				</cfif>
				<cfset catCount++>
				<cfset sData = {}>
				<cfset pData = {}>
				<cfif StructKeyExists(products.SalesData,prodID)>
					<cfset sData = StructFind(products.SalesData,prodID)>
				</cfif>
				<cfif StructKeyExists(products.PurchData,prodID)>
					<cfset pData = StructFind(products.PurchData,prodID)>
				</cfif>
				<tr class="product-line"
					data-category-id="#pcatID#"
					data-sales-bfwd="#val(sData.BFwd)#"
					data-purch-bfwd="#val(pData.BFwd)#"
					data-sales-total="#val(sData.total)#"
					data-purch-total="#val(pData.total)#"
					data-retail-price="#val(siOurPrice)#"
					data-unit-trade="#val(siUnitTrade)#"
					data-vat-rate="#val(prodVATRate)#">
					<td>#prodRef#<br />
						<span class="sod_status disable-select" data-id="#prodID#">#prodStatus#</span>
					</td>
                    <td>#prodID#</td>
					<td><a href="productStock6.cfm?product=#prodID#" target="stockcheck">#prodTitle#</a></td>
					<cfif val(siOurPrice) eq 0>
						<cfset class = "priceErr">
					<cfelse>
						<cfset class = "">
					</cfif>
					<td align="center" class="#class#">
						<cfif val(siOurPrice) eq 0>
							&pound; missing
						<cfelse>
							#siUnitSize#<br />
							&pound;#siOurPrice# <span class="tiny">#GetToken(" |PM",val(prodPriceMarked)+1,"|")#</span>
						</cfif>
					</td>
					<td align="center" class="openstock disable-select" data-id="#prodID#">#prodStockLevel#</td>
					<td width="50" align="right">
						<span class="sale">#val(sData.BFwd)#</span><br /><span class="purch">#val(pData.BFwd)#</span>
					</td>
					<cfset openStock = prodStockLevel + val(pData.BFwd) - val(sData.BFwd)>
					<td class="opening-bfwd">#openStock#</td>
					<cfloop list="jan,feb,mar,apr,may,jun,jul,aug,sep,oct,nov,dec" index="mnth">
						<td width="26" align="right" class="mnthStk">
							<cfset sMnth = 0>
							<cfif StructKeyExists(sData,mnth)>
								<cfset sMnth = StructFind(sData,mnth)>
							</cfif>
							<cfset pMnth = 0>
							<cfif StructKeyExists(pData,mnth)>
								<cfset pMnth = StructFind(pData,mnth)>
							</cfif>
							<span class="sale"><cfif sMnth neq 0>#sMnth#<cfelse>&nbsp;</cfif><br /></span>
							<span class="purch"><cfif pMnth neq 0>#pMnth#<cfelse>&nbsp;</cfif></span>
						</td>
					</cfloop>
					<td width="50" align="right">
						<span class="sale">#sData.total#<br /></span>
						<span class="purch">#pData.total#</span>
					</td>
					<td width="50" align="right">
						<span class="sale">#val(sData.BFwd) + sData.total#<br /></span>
						<span class="purch overall-purch">
							#prodStockLevel + val(pData.BFwd) + pData.total#
						</span>
					</td>
					<cfset closeStock = openStock + val(pData.total) - val(sData.total)>
					<cfset categoryTotal += closeStock>
					<cfif closeStock lt 0>
						<cfset class = "stkErr">
					<cfelse><cfset class = "stkOK"></cfif>
					<td width="50" align="right" class="#class# close-stock">
						#closeStock#
					</td>
					<cfset retailValue = closeStock * siOurPrice>
					<cfset retailTotal += retailValue>
					<td align="right" class="retail-value">
						#DecimalFormat(retailValue)#
					</td>
					<cfset tradeValue = closeStock * (siUnitTrade * (1 + (prodVATRate /100)))>
					<cfset tradeTotal += tradeValue>
					<td align="right" class="trade-value">
						#DecimalFormat(tradeValue)#
					</td>
					<td></td>
					<td></td>
				</tr>
			</cfloop>
			<cfif categoryTotal neq 0>
				<tr class="category-total" data-category-id="#categoryID#">
					<td colspan="2" align="right">#catCount# records.</td>
					<td colspan="19" align="right">Category Total</td>
					<td align="right" class="cat-stock"><strong>#categoryTotal#</strong></td>
					<td align="right" class="cat-retail"><strong>#DecimalFormat(retailTotal)#</strong></td>
					<td align="right" class="cat-trade"><strong>#DecimalFormat(tradeTotal)#</strong></td>
				
					<cfset profit = retailTotal - tradeTotal>
					<cfset POR = 0>
					<cfif retailTotal neq 0>
						<cfset POR = (profit / retailTotal) * 100>
					</cfif>
				
					<td align="right" class="cat-profit"><strong>#DecimalFormat(profit)#</strong></td>
					<td align="right" class="cat-por"><strong>#DecimalFormat(POR)#%</strong></td>
				</tr>
			</cfif>
			<cfset retailGrandTotal += retailTotal>
			<cfset tradeGrandTotal += tradeTotal>
			<tr id="grand-total-row">
				<td colspan="2" align="right">#recCount# records.</td>
				<td colspan="19" align="right">Grand Total</td>
				<td align="right" class="grand-stock"></td>		<!--- filled by javascript --->
				<td align="right" class="grand-retail"><strong>#DecimalFormat(retailGrandTotal)#</strong></td>
				<td align="right" class="grand-trade"><strong>#DecimalFormat(tradeGrandTotal)#</strong></td>
				<cfset profit = retailGrandTotal - tradeGrandTotal>
				<cfif retailGrandTotal neq 0>
					<cfset POR = (profit / retailGrandTotal) * 100>
				<cfelse>
					<cfset POR = 0>
				</cfif>
				<td align="right" class="grand-profit"><strong>#DecimalFormat(profit)#</strong></td>
				<td align="right" class="grand-por"><strong>#DecimalFormat(POR)#%</strong></td>
			</tr>
		</table>
		<div class="no-print">
			<table class="footnote">
				<tr>
					<td>
						<table>
							<tr><th colspan="2">Negative opening stock is caused by:-</th></tr>
							<tr><td>1</td><td>Stock not sold through till, e.g taken for Bunnery or home.</td></tr>
							<tr><td>2</td><td>Incorrect product assigned with the received stock.</td></tr>
							<tr><td>3</td><td>Theft.</td></tr>
							<tr><td class="stkErr"></td><td>Errors are marked in yellow.</td></tr>
						</table>
					</td>
					<td>
						<table>
							<tr><th colspan="2">Negative closing stock is caused by:-</th></tr>
							<tr><td>1</td><td>Product received but not booked in.</td></tr>
							<tr><td>2</td><td>Wrong product booked in.</td></tr>
							<tr><td>3</td><td>Opening stock figure not declared.</td></tr>
							<tr><td>&nbsp;</td><td></td></tr>
						</table>
					</td>
				</tr>
			</table>
		</div>
	</cfif>	

</cfoutput>
</body>
</html>
