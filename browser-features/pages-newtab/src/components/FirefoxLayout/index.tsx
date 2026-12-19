export function FirefoxLayout() {
  return (
    <div className="flex justify-center items-center mb-8">
      <img
        src={new URL("../../../../../veyl-branding/veyl-app-128.png", import.meta.url).href}
        alt="Veyl logo"
        className="w-16 h-16 mr-4"
      />
      <img
        src={new URL("../../../../../veyl-branding/veyl-lockup-dark.svg", import.meta.url).href}
        alt="Veyl"
        className="h-12"
      />
    </div>
  );
}
