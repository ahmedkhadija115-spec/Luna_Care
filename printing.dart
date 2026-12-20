import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Opens an invoice in a new browser tab and starts printing it.
/// In the print window the user can also choose "Save as PDF".
/// Returns false if the browser blocked the new tab.
bool printInvoice(
  Map<String, String> invoice, {
  required String issuedTo,
  required String preparedBy,
}) {
  const esc = HtmlEscape();
  String v(String key) => esc.convert(invoice[key] ?? '-');
  final status = (invoice['status'] ?? '').toLowerCase();
  final statusColor = status == 'paid'
      ? '#16a06b'
      : status == 'overdue'
      ? '#e5484d'
      : '#e38b12';
  final html =
      '''<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>Invoice ${v('invoice')} - LUNA CARE</title>
<style>
  body { font-family: Arial, Helvetica, sans-serif; color: #10233a; margin: 0; padding: 40px; }
  .sheet { max-width: 760px; margin: 0 auto; }
  .top { display: flex; justify-content: space-between; align-items: flex-start; border-bottom: 3px solid #246bfd; padding-bottom: 18px; }
  .brand { font-size: 26px; font-weight: 800; letter-spacing: 2px; color: #0f2a47; }
  .brand small { display: block; font-size: 12px; letter-spacing: 0; color: #6b7c93; font-weight: 400; margin-top: 4px; }
  .title { text-align: right; }
  .title h1 { margin: 0; font-size: 30px; color: #246bfd; }
  .title div { color: #6b7c93; margin-top: 6px; }
  .grid { display: flex; justify-content: space-between; margin: 28px 0; }
  .label { color: #6b7c93; font-size: 12px; text-transform: uppercase; letter-spacing: 1px; }
  .value { font-size: 16px; font-weight: 700; margin-top: 4px; }
  table { width: 100%; border-collapse: collapse; margin-top: 10px; }
  th { text-align: left; background: #f4f7fb; color: #6b7c93; font-size: 12px; text-transform: uppercase; padding: 12px; }
  td { padding: 14px 12px; border-bottom: 1px solid #e6edf5; }
  .right { text-align: right; }
  .total { font-size: 22px; font-weight: 800; }
  .status { display: inline-block; padding: 6px 14px; border-radius: 20px; color: #fff; font-weight: 700; background: $statusColor; }
  .foot { margin-top: 40px; color: #6b7c93; font-size: 12px; border-top: 1px solid #e6edf5; padding-top: 14px; }
  @media print { body { padding: 0; } }
</style></head>
<body><div class="sheet">
  <div class="top">
    <div class="brand">LUNA CARE<small>Hospital Management &middot; contact@lunacare.com &middot; (415) 555-0100</small></div>
    <div class="title"><h1>INVOICE</h1><div>${v('invoice')}</div></div>
  </div>
  <div class="grid">
    <div><div class="label">Billed to</div><div class="value">${esc.convert(issuedTo)}</div></div>
    <div><div class="label">Invoice date</div><div class="value">${v('date')}</div></div>
    <div><div class="label">Status</div><div class="value"><span class="status">${v('status')}</span></div></div>
  </div>
  <table>
    <tr><th>Description</th><th class="right">Amount</th></tr>
    <tr><td>Hospital services for ${esc.convert(issuedTo)}</td><td class="right">${v('amount')}</td></tr>
    <tr><td class="right total">Total</td><td class="right total">${v('amount')}</td></tr>
  </table>
  <div class="foot">Prepared by ${esc.convert(preparedBy)} with LUNA CARE. Thank you for choosing LUNA CARE.</div>
</div>
<script>window.onload = function () { window.focus(); window.print(); };</script>
</body></html>''';
  final win = globalContext.callMethod<JSObject?>(
    'open'.toJS,
    ''.toJS,
    '_blank'.toJS,
  );
  if (win == null) return false;
  final document = win.getProperty<JSObject>('document'.toJS);
  document.callMethod<JSAny?>('write'.toJS, html.toJS);
  document.callMethod<JSAny?>('close'.toJS);
  return true;
}
