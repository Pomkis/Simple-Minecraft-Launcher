import os
import requests
import zipfile
import shutil
from pathlib import Path

def mkdir():
    Path("bin").mkdir(exist_ok=True)
    Path("bin/natives").mkdir(exist_ok=True)

def download(url, filepath):
    rename = getrename(filepath)
    if os.path.exists(filepath) or os.path.exists(rename):
        return False
    
    try:
        response = requests.get(url, stream=True)
        response.raise_for_status()
        
        with open(filepath, 'wb') as f:
            for chunk in response.iter_content(chunk_size=8192):
                f.write(chunk)
        
        return True
        
    except requests.exceptions.RequestException:
        return False

def getrename(filepath):
    rename_mapping = {
        "bin/client.jar": "bin/minecraft.jar",
        "bin/jinput-2.0.5.jar": "bin/jinput.jar",
        "bin/lwjgl-2.9.0.jar": "bin/lwjgl.jar",
        "bin/lwjgl_util-2.9.0.jar": "bin/lwjgl_util.jar"
    }
    return rename_mapping.get(filepath, filepath)

def unzip():
    natives_files = [
        "bin/natives/lwjgl-platform-2.9.0-natives-windows.jar",
        "bin/natives/jinput-platform-2.0.5-natives-windows.jar"
    ]
    
    for native_file in natives_files:
        if os.path.exists(native_file):
            try:
                with zipfile.ZipFile(native_file, 'r') as zip_ref:
                    zip_ref.extractall("bin/natives")
                os.remove(native_file)
            except (zipfile.BadZipFile, Exception):
                pass
    
    deleteit = "bin/natives/META-INF"
    if os.path.exists(deleteit):
        try:
            if os.path.isdir(deleteit):
                shutil.rmtree(deleteit)
            else:
                os.remove(deleteit)
        except Exception:
            pass

def rename():
    rename_list = [
        {"old": "bin/client.jar", "new": "bin/minecraft.jar"},
        {"old": "bin/jinput-2.0.5.jar", "new": "bin/jinput.jar"},
        {"old": "bin/lwjgl-2.9.0.jar", "new": "bin/lwjgl.jar"},
        {"old": "bin/lwjgl_util-2.9.0.jar", "new": "bin/lwjgl_util.jar"}
    ]
    
    for file in rename_list:
        if os.path.exists(file["old"]) and not os.path.exists(file["new"]):
            os.rename(file["old"], file["new"])

def main():
    mkdir()
    
    files = [
        {"url": "https://libraries.minecraft.net/org/lwjgl/lwjgl/lwjgl/2.9.0/lwjgl-2.9.0.jar", "path": "bin/lwjgl-2.9.0.jar"},
        {"url": "https://libraries.minecraft.net/net/java/jinput/jinput/2.0.5/jinput-2.0.5.jar", "path": "bin/jinput-2.0.5.jar"},
        {"url": "https://libraries.minecraft.net/org/lwjgl/lwjgl/lwjgl_util/2.9.0/lwjgl_util-2.9.0.jar", "path": "bin/lwjgl_util-2.9.0.jar"},
        {"url": "https://launcher.mojang.com/v1/objects/465378c9dc2f779ae1d6e8046ebc46fb53a57968/client.jar", "path": "bin/client.jar"},
        {"url": "https://libraries.minecraft.net/org/lwjgl/lwjgl/lwjgl-platform/2.9.0/lwjgl-platform-2.9.0-natives-windows.jar", "path": "bin/natives/lwjgl-platform-2.9.0-natives-windows.jar"},
        {"url": "https://libraries.minecraft.net/net/java/jinput/jinput-platform/2.0.5/jinput-platform-2.0.5-natives-windows.jar", "path": "bin/natives/jinput-platform-2.0.5-natives-windows.jar"}
    ]
    
    for file_info in files:
        download(file_info["url"], file_info["path"])
    
    unzip()
    rename()

if __name__ == "__main__":
    main()