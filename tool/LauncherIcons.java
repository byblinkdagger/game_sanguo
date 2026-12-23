// Run from project root with JDK 17: java tool/LauncherIcons.java guanyu
import java.awt.Image;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.regex.Pattern;
import javax.imageio.ImageIO;

class LauncherIcons {
    static BufferedImage source;

    static BufferedImage scale(int size, boolean alpha) {
        var result = new BufferedImage(size, size,
                alpha ? BufferedImage.TYPE_INT_ARGB : BufferedImage.TYPE_INT_RGB);
        var g = result.createGraphics();
        g.drawImage(source.getScaledInstance(size, size, Image.SCALE_AREA_AVERAGING), 0, 0, null);
        g.dispose();
        return result;
    }

    static void png(Path path, int size) throws IOException {
        ImageIO.write(scale(size, false), "png", path.toFile());
    }

    // Windows ICO directory with one PNG payload per display size.
    static void windows() throws IOException {
        int[] sizes = {16, 24, 32, 48, 64, 128, 256};
        var dir = ByteBuffer.allocate(6 + sizes.length * 16).order(ByteOrder.LITTLE_ENDIAN);
        dir.putShort((short)0).putShort((short)1).putShort((short)sizes.length);
        var data = new ByteArrayOutputStream();
        for (int size : sizes) {
            int start = data.size();
            ImageIO.write(scale(size, true), "png", data);
            dir.put((byte)size).put((byte)size).putShort((short)0);
            dir.putShort((short)1).putShort((short)32);
            dir.putInt(data.size() - start).putInt(dir.capacity() + start);
        }
        try (var file = Files.newOutputStream(Path.of("windows/runner/resources/app_icon.ico"))) {
            file.write(dir.array());
            data.writeTo(file);
        }
    }

    public static void main(String[] args) throws IOException {
        if (args.length != 1 || !List.of("guanyu", "tiger", "treasure").contains(args[0])) {
            throw new IllegalArgumentException("Choose guanyu, tiger or treasure");
        }
        source = ImageIO.read(Path.of("art/icons", args[0] + ".png").toFile());
        String[] densities = {"mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"};
        int[] sizes = {48, 72, 96, 144, 192};
        for (int i = 0; i < sizes.length; i++) {
            png(Path.of("android/app/src/main/res/mipmap-" + densities[i], "ic_launcher.png"), sizes[i]);
        }
        var ios = Path.of("ios/Runner/Assets.xcassets/AppIcon.appiconset");
        var pattern = Pattern.compile("Icon-App-([0-9.]+)x[0-9.]+@([123])x.png");
        try (var files = Files.newDirectoryStream(ios, "Icon-App-*.png")) {
            for (Path path : files) {
                var m = pattern.matcher(path.getFileName().toString());
                if (!m.matches()) throw new IOException("Unknown icon size: " + path);
                png(path, (int)(Double.parseDouble(m.group(1)) * Integer.parseInt(m.group(2))));
            }
        }
        windows();
    }
}
