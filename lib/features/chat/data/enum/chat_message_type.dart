enum ChatMessageType {
  text('TEXT'),
  image('IMAGE'),
  voice('AUDIO');

  const ChatMessageType(this.apiValue);

  final String apiValue;
}
