// Dear Data 100 - Music Listening Habits Visualization
// Maps Spotify/Last.fm scrobbles grouped by daily activity and time of day

ArrayList<ScrobbleGlyph> glyphs = new ArrayList<ScrobbleGlyph>();
String activeTimeFilter = "ALL"; // controlled by number keys 1-5

// Display labels vs exact string values from the CSV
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

// Global variables for the bottom summary cards
String topArtist = "";
int topArtistCount = 0;
String topSong = "";
int topSongCount = 0;

void setup() {
  size(1120, 775);
  smooth();
  
  Table table = loadTable("music_data.csv", "header");
  
  // IntDict makes it way easier to tally up play counts without manual hashmaps
  IntDict artistFreq = new IntDict();
  IntDict songFreq = new IntDict();
  
  // Layout grid settings for the 4 activity columns
  float margin = 40;
  float gap = 20;
  float panelW = (width - margin * 2 - gap * 3) / 4.0; // works out to 245px per panel
  int colsPerPanel = 6;
  float spacingX = 36;
  float spacingY = 26.5; // kept tight enough so 105 items fit inside the Uni panel
  float startY = 165;
  
  for (int i = 0; i < table.getRowCount(); i++) {
    TableRow row = table.getRow(i);
    String ts = row.getString("timestamp");
    String artist = row.getString("artist");
    String track = row.getString("track");
    String genre = row.getString("genre");
    String activity = row.getString("activity");
    
    // Increment play counts as we read each row
    artistFreq.increment(artist);
    songFreq.increment(track + " — " + artist);
    
    // Figure out which column panel this track belongs to and its local grid slot
    int sec = getActivitySection(activity);
    int indexInSec = activityCounts[sec];
    activityCounts[sec]++;
    
    float panelX = margin + sec * (panelW + gap);
    // Center the 6-column dot grid horizontally inside its panel
    float gridStartX = panelX + (panelW - (colsPerPanel - 1) * spacingX) / 2.0;
    
    int col = indexInSec % colsPerPanel;
    int rowIdx = indexInSec / colsPerPanel;
    
    float x = gridStartX + col * spacingX;
    float y = startY + rowIdx * spacingY;
    
    // Create a new glyph object and store it in our ArrayList
    ScrobbleGlyph g = new ScrobbleGlyph(x, y, ts, artist, track, genre, activity);
    glyphs.add(g);
  }
  
  // Sort highest-to-lowest so index 0 gives us the most played artist and track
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

// Helper to match CSV activity string to panel index (0-3)
int getActivitySection(String act) {
  for (int i = 0; i < activityKeys.length; i++) {
    if (act.equals(activityKeys[i])) return i;
  }
  return 0; // fallback to first column just in case
}

void draw() {
  background(18, 20, 26); // dark mode canvas
  drawHeader();
  drawActivityPanels();
  
  // Keep track of whichever node the mouse is touching so we draw its tooltip last
  ScrobbleGlyph hovered = null;
  
  for (ScrobbleGlyph g : glyphs) {
    boolean dimmed = !activeTimeFilter.equals("ALL") && !g.timePeriod.equals(activeTimeFilter);
    g.display(dimmed);
    
    if (g.isMouseOver()) {
      hovered = g;
    }
  }
  
  drawTopStatsBar();
  drawLegend();
  
  // Draw tooltip after all glyphs so it never gets overlapped by neighboring dots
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
    
    // Background card
    fill(26, 29, 38);
    stroke(255, 18);
    strokeWeight(1);
    rect(px, panelY, panelW, panelH, 10);
    
    // Panel heading
    fill(238);
    noStroke();
    textAlign(CENTER, TOP);
    textSize(14);
    text(activityTitles[s], px + panelW / 2.0, panelY + 15);
    
    // Pill badge showing total tracks in this category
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
  
  // Left card: #1 Artist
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
  
  // Right card: #1 Song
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
  
  // Genre color swatches
  noStroke();
  fill(255, 195, 65);  ellipse(145, ly, 11, 11); fill(220); text("Pop", 157, ly);
  fill(255, 95, 110);  ellipse(205, ly, 11, 11); fill(220); text("Rock", 217, ly);
  fill(195, 120, 255); ellipse(270, ly, 11, 11); fill(220); text("R&B / Soul", 282, ly);
  fill(80, 185, 255);  ellipse(368, ly, 11, 11); fill(220); text("Hip-Hop / Rap", 380, ly);
  fill(145, 155, 170); ellipse(485, ly, 11, 11); fill(220); text("Other", 497, ly);
  
  // Time-of-day visual encoding key
  fill(175);
  text("TIME:", 575, ly);
  
  fill(210); ellipse(622, ly, 11, 11);
  text("Day (6AM–8PM)", 634, ly);
  
  noFill(); stroke(255, 140); strokeWeight(1.3); ellipse(748, ly, 16, 16);
  noStroke(); fill(210); ellipse(748, ly, 8, 8);
  text("Night (8PM–6AM)", 762, ly);
}

// Keyboard shortcuts for isolating specific times of day
void keyPressed() {
  if (key == '1') activeTimeFilter = "ALL";
  else if (key == '2') activeTimeFilter = "Morning";
  else if (key == '3') activeTimeFilter = "Afternoon";
  else if (key == '4') activeTimeFilter = "Evening";
  else if (key == '5') activeTimeFilter = "Night";
}

// =========================================================================
// ScrobbleGlyph Class: Encapsulates data and rendering for a single track
// =========================================================================
class ScrobbleGlyph {
  float x, y;
  float baseRadius = 13.5;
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
    
    // Pre-calculate color and time bucket once in constructor instead of every frame
    this.genreColor = computeGenreColor(genre);
    this.hourOfDay = parseHour(timestamp);
    this.timePeriod = computeTimePeriod(hourOfDay);
  }

  // Group sub-genres (e.g. "Indie Pop", "Alt-Rock") into 5 main color buckets
  color computeGenreColor(String g) {
    if (g.contains("Pop")) return color(255, 195, 65);
    if (g.contains("Rock")) return color(255, 95, 110);
    if (g.contains("R&B") || g.contains("Soul")) return color(195, 120, 255);
    if (g.contains("Hip-Hop") || g.contains("Rap") || g.contains("Trap")) return color(80, 185, 255);
    return color(145, 155, 170);
  }

  // Extract the hour integer from "YYYY-MM-DD HH:MM"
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
    
    // Fade out non-matching glyphs when a time filter is active
    float alpha = dimmed ? 35 : 255;
    boolean hovered = isMouseOver();
    float d = hovered ? baseRadius * 1.45 : baseRadius;

    // Outer halo ring highlights late-night listening (8 PM - 6 AM)
    if (timePeriod.equals("Night")) {
      noFill();
      stroke(255, alpha * 0.45);
      strokeWeight(1.2);
      ellipse(0, 0, d + 6, d + 6);
    }

    // Core genre circle
    fill(red(genreColor), green(genreColor), blue(genreColor), alpha);
    noStroke();
    ellipse(0, 0, d, d);

    // Small center dot distinguishes Afternoon/Evening from Morning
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
    
    // Clamp tooltip coordinates so it never clips off the right or top edges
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