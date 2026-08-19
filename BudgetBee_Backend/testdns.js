const dns = require("dns");

dns.resolveSrv(
  "_mongodb._tcp.budgetbeecluster.ye74dur.mongodb.net",
  (err, records) => {
    if (err) {
      console.error(err);
    } else {
      console.log(records);
    }
  }
);