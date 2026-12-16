(function () {
  var ns = $.namespace('pskl.service');

  ns.ClipboardService = function (piskelController) {
    this.piskelController = piskelController;
  };

  ns.ClipboardService.prototype.init = function () {
    window.addEventListener('copy', this._onCopy.bind(this), true);
    window.addEventListener('cut', this._onCut.bind(this), true);
    window.addEventListener('paste', this._onPaste.bind(this), true);
  };

  ns.ClipboardService.prototype.isEditableTarget_ = function (event) {
    var target = event && event.target;
    if (!target) {
      return false;
    }
    var tagName = target.nodeName ? target.nodeName.toUpperCase() : '';
    return tagName === 'INPUT' || tagName === 'TEXTAREA' || !!target.isContentEditable;
  };

  ns.ClipboardService.prototype._onCut = function (event) {
    if (this.isEditableTarget_(event)) {
      return;
    }
    $.publish(Events.CLIPBOARD_CUT, event);
  };

  ns.ClipboardService.prototype._onCopy = function (event) {
    if (this.isEditableTarget_(event)) {
      return;
    }
    $.publish(Events.CLIPBOARD_COPY, event);
  };

  ns.ClipboardService.prototype._onPaste = function (event) {
    if (this.isEditableTarget_(event)) {
      return;
    }
    $.publish(Events.CLIPBOARD_PASTE, event);
  };
})();
