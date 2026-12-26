mods["ReturnsAPI-ReturnsAPI"].auto{
    namespace = "DeClutter",
    mp = "true"
}
PATH = _ENV["!plugins_mod_folder_path"]

require("Config")
for _, folder in ipairs({"src"}) do
    local names = path.get_files(path.combine(PATH, folder))
    for _, name in ipairs(names) do
        require(name)
    end
end