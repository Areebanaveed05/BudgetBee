const dns = require("dns");

dns.setServers([
  "8.8.8.8",
  "1.1.1.1"
]);

dns.promises
  .resolveSrv("_mongodb._tcp.budgetbeecluster.ye74dur.mongodb.net")
  .then((result) => {
    console.log("DNS WORKING:");
    console.log(result);
  })
  .catch((error) => {
    console.error("DNS FAILED:");
    console.error(error);
  });