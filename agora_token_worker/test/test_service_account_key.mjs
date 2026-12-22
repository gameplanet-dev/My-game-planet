// مفتاح RSA مُولَّد للاختبار وحده؛ لا يخصّ أي بيئة حقيقية.
// مُستخرَج إلى وحدة مشتركة لأن أكثر من اختبار يحتاج توقيع JWT وهمي.
const testPrivateKey = [
  '-----BEGIN PRIVATE KEY-----',
  'MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQCKOsF8mO135KmD',
  'LWW4lG+/uE0C85L/T0YFfXHHcWa9etRfAEDOH5KUVUXeavlHm7v1uS7ThTBGk0et',
  'wJWLzYJ++AdimhAEK58G7WXvb7i9rnyn7Bv3yhec+jK2Eg3fOmKm60xIiiEissRd',
  '90qBSgAJCz3fEpcc9jjaqwwq5dW7PBZ3WFtlAsr1acJajUyYvMPV2kSHIvmVR7Ow',
  'oMlWA4VYdlZLMZmwaUTpNO6N9q8i6ZAlXeEo7kZinE1QAHH0dIT8JjFNOpQxKbAn',
  'IE+M2RfWJZZmr7lVMa2dl3m/y58+VGnDs14GxyaW6FJMa29EFtR5a9vOYfWQShqh',
  'DttvP+krAgMBAAECggEAEy5+GmfaTtCIrq8GYOvFlL7i05hbUK8pJ1U2DG1xyrTD',
  'HapvqRV722D4lhnAHS4WPM4Fb81ur+HQ3jf4SJ3XEFQjf4z40KtWS7l2c23MdBNE',
  '3G8znloJQXuoEoNE24eYQv4p6B21kBbAkHg4JY168xuqlUxYyJMTu/xlGYV/+EBK',
  'eb//pF5XpvuBbabvHAc3wPYGL7Wtw/aFr7lZHpMYDKDKUxxWM9ttQg8H/8XLHTIx',
  'HdnuVfzXahoVYI2+aoc8E7ApoT1jzzGxEXKLoqdsG6MmJ7iaHXb4xuZAXQ7242Pi',
  'Huwu93icrvaF7LDYtW6pMGEyZUlx3kXeNvxARhyraQKBgQC8bsw52thkdzz93Go7',
  '26sa5CVKM/dYM9PDF3HePMfnEbc/siaJX534z/DxOA/UTSq2yTK+Ma9vjrBloPBU',
  'oYTLlswK+2wZ1smP5MqE948rqiP7kt63woUM0q/jUl6YiSKnmw2Jsv4mvzFLRqqA',
  'aWD7kmhEOrJ1LjqEZRc3dXWgfQKBgQC7y4sugZlpX6zdKBL2FQbRtXbPeGDbXn+c',
  '6aSFhNn1t1k57/8x06IyJmmfq1TnRJRwGU2O2vgWonyNIMh5pXYmEGsuNXWlfVd6',
  'DUGYtMlLvy7PJsLB/a++8bjLwKBTRgeJ6ZDXqwNi4ll/4W24txdIcqvM6m/l9Dq3',
  'fgCJrvFIxwKBgAjPRU0PJj7MNFXKEE1sH7vKHtQxSccd5TChz/kL7mynL2IS+ipC',
  'Biiz0Bf2/wZ19SFGltC9ke4tRaH6vEG4q3S5QCDjUFKE8DeCAtXknRT1h2kjnLYK',
  'qh3HW+HM4A9RmgUsAp4FeExnc+6JBz+prZcVaTqHZACGgMXf1A4Lt8whAoGBALoM',
  'zbclbneW8guoyCBEdJ0OysaA3HR5CrTKRNSC6e0l2KAtxQX4RZiptbsaYuM8blMg',
  'vlXpWiASmpK3B+Z8prDPU2BUVlm99AxXVcWUVllU72sLW6gVTSg/EnXKQQw/NPjN',
  'DVKdep1c4o5vJ+T4f3inIs3A9Vs8u29Oxfmh+CnBAoGACO98w32iXd9P005AcXPk',
  'eTHbvIS3sjLdWvokFmxEf8rbQFvrw+pYNh1L1yUaN/CmiQJB180Re8kslgA0NjTu',
  'E0Rjy5gToFUhRcbEcVXJPFnkf9XGxNzhDW2Gl62Su8+D7Ezjqd/ML+ZjLC8GAWq3',
  'M7N8GcxCDg9I3NFgqQbk1iU=',
  '-----END PRIVATE KEY-----',
].join('\n');

export default testPrivateKey;
