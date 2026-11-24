ArrayList<ScrobbleGlyph> glyphs = new ArrayList<ScrobbleGlyph>();
String activeTimeFilter = "ALL"; // Keys 1-5 filter by time of day

String[] activityTitles = {
  "UNI / STUDYING",
  "GAMING",
  "COMMUTING",
  "ASLEEP"
};

String[] activityKeys = {
  "Uni/studying",
  "Gaming",
  "Commuting to uni/work",
  "Asleep"
};

int[] activityCounts = new int[4];

// Summary stats calculated dynamically from the CSV
String topArtist = "";
int topArtistCount = 0;
String topSong = "";
int topSongCount = 0;

void setup() {
  size(1120, 775);
  smooth();
  
  Table table = loadTable("music_data.csv", "header");
  
  // Track frequencies using Processing's built-in IntDict
  IntDict artistFreq = new IntDict();
  IntDict songFreq = new IntDict();
  
  float margin = 40;
  float gap = 20;
  float panelW = (width - margin * 2 - gap * 3) / 4.0; // 245px per panel
  int colsPerPanel = 6;
  float spacingX = 36;
  float spacingY = 30;
  float startY = 175;
  
  for (int i = 0; i < table.getRowCount(); i++) {
    TableRow row = table.getRow(i);
    String ts = row.getString("timestamp");
    String artist = row.getString("artist");
    String track = row.getString("track");
    String genre = row.getString("genre");
    String activity = row.getString("activity");
    
    // Update top artist and top song counts
    artistFreq.increment(artist);
    songFreq.increment(track + " — " + artist);
    
    int sec = getActivitySection(activity);
    int indexInSec = activityCounts[sec];
    activityCounts[sec]++;
    
    float panelX = margin + sec * (panelW + gap);
    float gridStartX = panelX + (panelW - (colsPerPanel - 1) * spacingX) / 2.0;
    
    int col = indexInSec % colsPerPanel;
    int rowIdx = indexInSec / colsPerPanel;
    
    float x = gridStartX + col * spacingX;
    float y = startY + rowIdx * spacingY;
    
    ScrobbleGlyph g = new ScrobbleGlyph(x, y, ts, artist, track, genre, activity);
    glyphs.add(g);
  }
  
  // Sort frequencies descending to grab the #1 artist and #1 song
  artistFreq.sortValuesReverse();
  if (artistFreq.size() > 0) {
    topArtist = artistFreq.key(0);
    topArtistCount = artistFreq.value(0);
  }
  
  songFreq.sortValuesReverse();
  if (songFreq.size() > 0) {
    topSong = songFreq.key(0);
    topSongCount = songFreq.value(0);
  }
}

int getActivitySection(String act) {
  for (int i = 0; i < activityKeys.length; i++) {
    if (act.equals(activityKeys[i])) return i;
  }
  return 0;
}

void draw() {
  background(18, 20, 26); // Dark slate background
  drawHeader();
  drawActivityPanels();
  
  ScrobbleGlyph hovered = null;
  
  // Display all glyph objects
  for (ScrobbleGlyph g : glyphs) {
    boolean dimmed = !activeTimeFilter.equals("ALL") && !g.timePeriod.equals(activeTimeFilter);
    g.display(dimmed);
    
    if (g.isMouseOver()) {
      hovered = g;
    }
  }
  
  drawTopStatsBar();
  drawLegend();
  
  // Draw tooltip above everything else
  if (hovered != null) {
    hovered.drawTooltip();
  }
}

void drawHeader() {
  fill(242);
  textAlign(LEFT, BASELINE);
  textSize(21);
  text("DEAR DATA 100: MUSIC HABITS BY ACTIVITY (" + glyphs.size() + " SCROBBLES)", 40, 42);
  
  textSize(12);
  fill(145, 155, 175);
  text("Hover any glyph for song details  |  Filter by time of day: [1] All   [2] Morning   [3] Afternoon   [4] Evening   [5] Night", 40, 64);
}

void drawActivityPanels() {
  float margin = 40;
  float gap = 20;
  float panelW = (width - margin * 2 - gap * 3) / 4.0;
  float panelY = 85;
  float panelH = 560;
  
  for (int s = 0; s < 4; s++) {
    float px = margin + s * (panelW + gap);
    
    // Dark card background
    fill(26, 29, 38);
    stroke(255, 18);
    strokeWeight(1);
    rect(px, panelY, panelW, panelH, 10);
    
    // Activity Title
    fill(238);
    noStroke();
    textAlign(CENTER, TOP);
    textSize(14);
    text(activityTitles[s], px + panelW / 2.0, panelY + 15);
    
    // Track count badge
    fill(80, 185, 255, 35);
    rect(px + panelW / 2.0 - 42, panelY + 38, 84, 19, 9);
    fill(130, 205, 255);
    textSize(11);
    text(activityCounts[s] + " tracks", px + panelW / 2.0, panelY + 41);
  }
}

void drawTopStatsBar() {
  float barY = 660;
  float barH = 44;
  float halfW = (width - 100) / 2.0;
  
  // Left Box: Most Listened Artist
  fill(26, 29, 38);
  stroke(255, 22);
  strokeWeight(1);
  rect(40, barY, halfW, barH, 8);
  
  noStroke();
  textAlign(LEFT, CENTER);
  textSize(11);
  fill(145, 155, 175);
  text("MOST LISTENED ARTIST:", 56, barY + barH / 2.0);
  
  textSize(13);
  fill(255, 195, 65);
  text(topArtist + "  (" + topArtistCount + " plays)", 202, barY + barH / 2.0);
  
  // Right Box: Most Listened Song
  float rightX = 40 + halfW + 20;
  fill(26, 29, 38);
  stroke(255, 22);
  strokeWeight(1);
  rect(rightX, barY, halfW, barH, 8);
  
  noStroke();
  textSize(11);
  fill(145, 155, 175);
  text("MOST LISTENED SONG:", rightX + 16, barY + barH / 2.0);
  
  textSize(13);
  fill(130, 205, 255);
  text(topSong + "  (" + topSongCount + " plays)", rightX + 152, barY + barH / 2.0);
}

void drawLegend() {
  float ly = 735;
  textAlign(LEFT, CENTER);
  textSize(12);
  fill(175);
  text("GENRE (Color):", 40, ly);
  
  noStroke();
  fill(255, 195, 65);  ellipse(145, ly, 11, 11); fill(220); text("Pop", 157, ly);
  fill(255, 95, 110);  ellipse(205, ly, 11, 11); fill(220); text("Rock", 217, ly);
  fill(195, 120, 255); ellipse(270, ly, 11, 11); fill(220); text("R&B / Soul", 282, ly);
  fill(80, 185, 255);  ellipse(368, ly, 11, 11); fill(220); text("Hip-Hop / Rap", 380, ly);
  fill(145, 155, 170); ellipse(485, ly, 11, 11); fill(220); text("Other", 497, ly);
  
  // Time of day indicators
  fill(175);
  text("TIME:", 575, ly);
  
  // Daytime solid dot
  fill(210); ellipse(622, ly, 11, 11);
  text("Day (6AM–8PM)", 634, ly);
  
  // Nighttime outer ring
  noFill(); stroke(255, 140); strokeWeight(1.3); ellipse(748, ly, 16, 16);
  noStroke(); fill(210); ellipse(748, ly, 8, 8);
  text("Night (8PM–6AM)", 762, ly);
}

void keyPressed() {
  if (key == '1') activeTimeFilter = "ALL";
  else if (key == '2') activeTimeFilter = "Morning";
  else if (key == '3') activeTimeFilter = "Afternoon";
  else if (key == '4') activeTimeFilter = "Evening";
  else if (key == '5') activeTimeFilter = "Night";
}

// =========================================================================
// CODING REQUIREMENT: Custom Class representing each music scrobble
// =========================================================================
class ScrobbleGlyph {
  float x, y;
  float baseRadius = 15;
  String timestamp, artist, track, genre, activity, timePeriod;
  int hourOfDay;
  color genreColor;

  ScrobbleGlyph(float x, float y, String timestamp, String artist, String track, String genre, String activity) {
    this.x = x;
    this.y = y;
    this.timestamp = timestamp;
    this.artist = artist;
    this.track = track;
    this.genre = genre;
    this.activity = activity;
    this.genreColor = computeGenreColor(genre);
    this.hourOfDay = parseHour(timestamp);
    this.timePeriod = computeTimePeriod(hourOfDay);
  }

  color computeGenreColor(String g) {
    if (g.contains("Pop")) return color(255, 195, 65);
    if (g.contains("Rock")) return color(255, 95, 110);
    if (g.contains("R&B") || g.contains("Soul")) return color(195, 120, 255);
    if (g.contains("Hip-Hop") || g.contains("Rap") || g.contains("Trap")) return color(80, 185, 255);
    return color(145, 155, 170);
  }
  int parseHour(String ts) {
    String[] parts = split(ts, " ");
    if (parts.length > 1) {
      String[] timeParts = split(parts[1], ":");
      return int(timeParts[0]);
    }
    return 12;
  }

  String computeTimePeriod(int h) {
    if (h >= 6 && h < 12) return "Morning";
    if (h >= 12 && h < 17) return "Afternoon";
    if (h >= 17 && h < 20) return "Evening";
    return "Night";
  }

  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < baseRadius * 0.85;
  }

  void display(boolean dimmed) {
    pushMatrix();
    translate(x, y);
    
    float alpha = dimmed ? 35 : 255;
    boolean hovered = isMouseOver();
    float d = hovered ? baseRadius * 1.45 : baseRadius;

    // 1. Nighttime halo ring (8 PM - 6 AM)
    if (timePeriod.equals("Night")) {
      noFill();
      stroke(255, alpha * 0.45);
      strokeWeight(1.2);
      ellipse(0, 0, d + 6, d + 6);
    }

    // 2. Main Genre Circle
    fill(red(genreColor), green(genreColor), blue(genreColor), alpha);
    noStroke();
    ellipse(0, 0, d, d);

    // 3. Inner center dot for Afternoon/Evening subtle distinction
    if (timePeriod.equals("Afternoon") || timePeriod.equals("Evening")) {
      fill(18, 20, 26, alpha * 0.65);
      ellipse(0, 0, 4, 4);
    }
    
    popMatrix();
  }

  void drawTooltip() {
    String line1 = track + " — " + artist;
    String line2 = genre + "  |  " + timePeriod + "  (" + timestamp + ")";
    
    textSize(12);
    float boxW = max(textWidth(line1), textWidth(line2)) + 26;
    float boxH = 48;
    
    float tx = constrain(x + 16, 20, width - boxW - 20);
    float ty = constrain(y - 56, 20, height - boxH - 20);
    
    fill(32, 36, 48, 248);
    stroke(255, 55);
    strokeWeight(1);
    rect(tx, ty, boxW, boxH, 8);
    
    fill(255);
    noStroke();
    textAlign(LEFT, TOP);
    text(line1, tx + 13, ty + 8);
    
    fill(170, 180, 200);
    textSize(11);
    text(line2, tx + 13, ty + 26);
  }
}