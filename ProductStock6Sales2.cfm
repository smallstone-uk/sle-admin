
<cftry>
	<cfset callback = true>
	<cfsetting showdebugoutput="no">
	<cfobject component="code/ProductStock6" name="pstock">
	<cfset parm = {}>
	<cfset parm.datasource = application.site.datasource1>
	<cfset parm.form = form>
	<cfset productData = pstock.AnalysisSalesItems(parm)>
<cfdump var="#productData#" label="" expand="false">
	<script type="text/javascript">
		$(document).ready(function() {
			function checkForm () {
				var valid = true;
			
				// Remove previous validation messages
				$('#SaleForm .err').remove();
			
				// Validate Sale Date
				var saleDate = $.trim($('#SaleForm #ehTimestamp').val());
			
				if (saleDate === '') {
					$('#SaleForm #ehTimestamp').after(
						'<div class="err">Please enter a sale date.</div>'
					);
					valid = false;
				} else {
					var dateParts = saleDate.split('-');
			
					if (dateParts.length !== 3) {
						$('#SaleForm #ehTimestamp').after(
							'<div class="err">Please enter a valid sale date.</div>'
						);
						valid = false;
					} else {
						var dateValue = new Date(
							dateParts[0],
							dateParts[1] - 1,
							dateParts[2]
						);
			
						// Check that the date is valid and not in the future
						if (
							dateValue.getFullYear() != dateParts[0] ||
							dateValue.getMonth() != dateParts[1] - 1 ||
							dateValue.getDate() != dateParts[2] ||
							dateValue > new Date(new Date().setHours(0, 0, 0, 0))
						) {
							$('#SaleForm #ehTimestamp').after(
								'<div class="err">Please enter a valid date (not in the future).</div>'
							);
							valid = false;
						}
					}
				}
			
				// Validate Quantity
				var qty = $.trim($('#SaleForm #eiQty').val());
			
				if (qty === '') {
					$('#SaleForm #eiQty').after(
						'<div class="err">Please enter a quantity.</div>'
					);
					valid = false;
				} else if (!$.isNumeric(qty) || parseFloat(qty) <= 0) {
					$('#SaleForm #eiQty').after(
						'<div class="err">Quantity must be a number greater than zero.</div>'
					);
					valid = false;
				}
			
				// Focus the first invalid field
				if (!valid) {
					$('#SaleForm .err:first').prevAll('input').first().focus();
				}
			
				return valid;
			}

			$('#AddSale').click(function(e) {
				$('#AddSale').hide();
				$('#AddSaleForm').show();
			})
/*			$('#btnSubmit').click(function(e) {
				var dataOK = false;
				$('div.err').remove();
				dataOK = checkForm();
				if (dataOK) {
					AddSale('#SaleForm','#salesdiv');
				}
				e.preventDefault();			
			})*/

			$('#SaleForm').on('submit', function(e) {
				e.preventDefault();
			
				if (checkForm()) {
					AddSale('#SaleForm', '#salesdiv');
				}
			});

			$('.datepicker').datepicker({dateFormat: "yy-mm-dd",changeMonth: true,changeYear: true,showButtonPanel: true, 
				maxDate: new Date, minDate: new Date(2018, 1 - 1, 1)});
		});
	</script>
	
	<cfoutput>
		<cfloop query="productData.QProdInfo">
			<table class="tableList" border="1" width="100%">
				<tr>
					<th>ID</th>
					<th>Product Title</th>
					<th>Unit Size</th>
					<th>Case Qty</th>
					<th>Our Price</th>
					<th>VAT Rate</th>
					<th>Status</th>
					<th>Group</th>
					<th>Category</th>
				</tr>
				<tr>
					<td align="center">#prodID#</td>
					<td align="center">#prodTitle#</td>
					<td align="center">#siUnitSize#</td>
					<td align="center">#siPackQty#</td>
					<td align="center">&pound;#siOurPrice# #productData.priceMarked#</td>
					<td align="center">#prodVATRate#%</td>
					<td align="center">#prodStatus#</td>
					<td align="center">#pgTitle#</td>
					<td align="center">#pcatTitle#</td>
				</tr>
			</table>
		</cfloop>
		<table class="tableList" border="1" width="50%">
			<tr>
				<th align="right">Date</th>
				<th align="center">Sales</th>
				<th align="center">Waste</th>
				<td>&nbsp;</td>
				<th align="right">Net</th>
				<th align="right">VAT</th>
				<th align="right">Waste</th>
				<td>&nbsp;</td>
				<th align="right">Trade</th>
				<th align="right">Profit</th>
				<th align="right">POR%</th>
			</tr>
			<cfset dateKeys = ListSort(StructKeyList(productData.data,","),"numeric","desc")>
			<cfloop list="#dateKeys#" index="key">
				<cfset data = StructFind(productData.data,key)>
				<tr>
					<td align="right">#data.dateTitle#</td>
					<td align="center">#data.numSales#</td>
					<td align="center">#data.numWaste#</td>
					<td>&nbsp;</td>
					<td align="right">#pstock.formatNum(data.valueNet)#</td>
					<td align="right">#pstock.formatNum(data.valueVAT)#</td>
					<td align="right">#pstock.formatNum(data.valueWaste)#</td>
					<td>&nbsp;</td>
					<td align="right">#pstock.formatNum(data.valueTrade)#</td>
					<td align="right">#pstock.formatNum(data.valueProfit)#</td>
					<td align="right">#pstock.formatNum(data.POR)#%</td>
				</tr>
			</cfloop>
			<tr>
				<th align="left">Totals</th>
				<th align="center">#productData.totals.sold#</th>
				<th align="center">#productData.totals.waste#</th>
				<th></th>
				<th align="right">#pstock.formatNum(productData.totals.net)#</th>
				<th align="right">#pstock.formatNum(productData.totals.VAT)#</th>
				<th align="right">#pstock.formatNum(productData.totals.wasteValue)#</th>
				<th></th>
				<th align="right">#pstock.formatNum(productData.totals.trade)#</th>
				<th align="right">#pstock.formatNum(productData.totals.profit)#</th>
				<th align="right">#pstock.formatNum(productData.totals.POR)#%</th>
			</tr>
			<tr>
				<td colspan="3">
					<button id="AddSale">Add Sale Adjustment</button>
				</td>
			</tr>
		</table>
		<div id="AddSaleForm">
			<form name="SaleForm" id="SaleForm" method="post" enctype="multipart/form-data">
				<cfloop query="productData.QProdInfo">
					<input type="hidden" name="productID" id="productID" value="#prodID#" />
					<input type="hidden" name="OurPrice" id="OurPrice" value="#siOurPrice#" />
					<input type="hidden" name="siUnitTrade" id="siUnitTrade" value="#siUnitTrade#" />
					<input type="hidden" name="prodVATRate" id="prodVATRate" value="#prodVATRate#" />
					<table border="1" class="tableList3">
						<tr>
							<th>Sale Date</th>
							<td><input type="text" name="ehTimestamp" id="ehTimestamp" size="10" autocomplete="off" class="datepicker" value="" /></td>
						</tr>
						<tr>
							<th>Quantity</th>
							<td><input type="text" name="eiQty" id="eiQty" size="10" autocomplete="off" /></td>
						</tr>
						<tr>
							<td colspan="2"><input type="submit" name="btnSubmit" id="btnSubmit" class="field" value="Save Sale" /></td>
						</tr>
					</table>
				</cfloop>
			</form>
		</div>
	</cfoutput>
			
<cfcatch type="any">
	<cfdump var="#cfcatch#" label="" expand="yes" format="html" 
		output="#application.site.dir_logs#err-#DateFormat(Now(),'yyyymmdd')#-#TimeFormat(Now(),'HHMMSS')#.htm">
</cfcatch>
</cftry>
