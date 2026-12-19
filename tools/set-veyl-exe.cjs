const path = require("node:path");
const { pathToFileURL } = require("node:url");

const [exe, icon] = process.argv.slice(2);
if (!exe || !icon) throw new Error("Expected executable and icon paths");

import(pathToFileURL(path.resolve(__dirname, "../.veyl-tools/node_modules/rcedit/lib/index.js")).href).then(({ rcedit }) => rcedit(path.resolve(exe), {
  icon: path.resolve(icon),
  "version-string": {
    CompanyName: "Veyl",
    FileDescription: "Veyl Browser",
    InternalName: "Veyl",
    OriginalFilename: "veyl.exe",
    ProductName: "Veyl Browser",
  },
})).catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
