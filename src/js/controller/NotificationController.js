(function () {
  var ns = $.namespace('pskl.controller');

  ns.NotificationController = function () {
    this.timeoutId_ = 0;
  };

  /**
   * @public
   */
  ns.NotificationController.prototype.init = function() {
    $.subscribe(Events.SHOW_NOTIFICATION, this.displayMessage_.bind(this));
    $.subscribe(Events.HIDE_NOTIFICATION, this.removeMessage_.bind(this));
  };

  /**
   * @private
   */
  ns.NotificationController.prototype.displayMessage_ = function (evt, messageInfo) {
    this.removeMessage_();

    var message = document.createElement('div');
    message.id = 'user-message';
    message.className = 'user-message';
    var content = messageInfo.content || '';
    message.innerHTML = messageInfo.allowHtml ?
      content : pskl.utils.escapeHtml(content);
    message.innerHTML = message.innerHTML + '<div title="Close message" class="close">x</div>';
    document.body.appendChild(message);

    message.querySelector('.close').addEventListener('click', this.removeMessage_.bind(this));

    if (messageInfo.hideDelay) {
      this.timeoutId_ = window.setTimeout(this.removeMessage_.bind(this), messageInfo.hideDelay);
    }
  };

  /**
   * @private
   */
  ns.NotificationController.prototype.removeMessage_ = function (evt) {
    if (this.timeoutId_) {
      window.clearTimeout(this.timeoutId_);
      this.timeoutId_ = 0;
    }
    var message = document.querySelector('#user-message');
    if (message) {
      message.parentNode.removeChild(message);
    }
  };
})();
