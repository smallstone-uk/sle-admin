<cfset callback=1>
<cfsetting showdebugoutput="no">
<cfparam name="print" default="false">

<cfobject component="code/products" name="prod">
<cfobject component="code/ProductStock3" name="pstock">
<cfset parm={}>
<cfset parm.datasource=application.site.datasource1>
<cfset openitems=pstock.LoadOrderProductList(parm)>

<script type="text/javascript">
	$(document).ready(function() { 
		$('.selectAll').click(function(e) {
			var id=$(this).val();
			if(this.checked) {
				$('.selectitem'+id).prop({checked: true});
				$('#controls').show();
			} else {
				$('.selectitem'+id).prop({checked: false});
				$('#controls').hide();
			};
		});
		$('a').click(function () {
			this.blur(); // or $(this).blur();
			  //...  
		});
		$('.item').click(function(e) {
			var show=false;
			$('.item').each(function() {
				if(this.checked) {
					show=true;
				};
			});
			if (show) {
				$('#controls').show();
			} else {
				$('#controls').hide();
			}
		});
/*		$('#btnMark').click(function(e) {
			MarkStockItems('#listForm','#marking');
			e.preventDefault();
		});
*/
		$('#btnMark').click(function(e) {
			if (confirm('Are you sure these items are out of stock? Please ensure they are not charged on the invoice or substituted.')) {
				MarkStockItems('#listForm','#marking');
			} else {
				alert('Operation cancelled');
			}
			e.preventDefault();
		});
		$('#btnBookIn').click(function(e) {
			if (confirm('Are you sure these items have been received.')) {
				BookStockIn('#listForm','#marking');
			} else {
				alert('Operation cancelled');
			}
			e.preventDefault();
		});
	});
</script>

<style>
	.orderHeader {background-color:#9CF !important;}
</style>

<cftry>
	<cfoutput>
		<h3>Unscanned Items (#ArrayLen(openitems.list)#)</h3>
		<form method="post" id="listForm">
			<div style="width:100%;height:550px;overflow-y:scroll;">
				<table class="tableList" border="1" width="100%">
					<cfset ref="">
					<cfset caseCount = 0>
					<cfloop array="#openitems.list#" index="i">
						<cfif ref neq i.orderref>
							<cfset ref=i.orderref>
							<cfif caseCount neq 0>
								<tr>
									<th colspan="6" align="right">Total Cases</th>
									<th align="center">#caseCount#</th>
								</tr>
								<cfset caseCount = 0>
							</cfif>
							<tr>
								<th class="orderHeader" width="5%"><input type="checkbox" class="selectAll" value="#i.orderref#" /></th>
								<th class="orderHeader">Ref</th>
								<th class="orderHeader" align="left">Order: #i.orderref# - &nbsp; #DateFormat(i.orderdate,"ddd dd-mmm-yy")#</th>
								<th class="orderHeader">Size</th>
								<th class="orderHeader">RRP</th>
								<th class="orderHeader">Info</th>
								<th class="orderHeader" width="15%">Cases</th>
							</tr>
						</cfif>
						<cfset caseCount += i.boxes>
						<tr>
							<td><input type="checkbox" name="selectitem" class="item selectitem#i.orderref#" value="#i.ID#" /></td>
							<td>#i.prodRef#</td>
							<td><b>#i.title#</b></td>
							<td>#i.UnitSize#</td>
							<td>&pound;#DecimalFormat(i.RRP)#</td>
							<td><a href="productStock6.cfm?product=#i.prodID#" target="_blank"><img src="images/icons/info.jpg" width="25" /></a></td>
							<td align="center">#i.boxes#</td>
						</tr>
					</cfloop>
					<tr>
						<th colspan="6" align="right">Total Cases</th>
						<th align="center">#caseCount#</th>
					</tr>
				</table>
			</div>
			<div id="controls" style="display:none;margin:10px 0;">
				<input type="button" id="btnMark" value="Out of Stock" style="float:left;"><span id="marking" style="float:right;"></span>
				<input type="button" id="btnBookIn" value="Book In" style="float:left;"><span id="marking" style="float:right;"></span>
				<div class="clear"></div>
			</div>
			<div class="clear"></div>
		</form>
	</cfoutput>

    <cfcatch type="any">
        <cfdump var="#cfcatch#" label="cfcatch" expand="no">
    </cfcatch>
</cftry>
