function fn() {
  var config = {
    baseUrl: karate.properties['baseUrl'] || 'https://serverest.dev'
  };

  karate.configure('connectTimeout', 10000);
  karate.configure('readTimeout', 15000);
  karate.configure('headers', {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  });

  return config;
}
