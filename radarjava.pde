import processing.serial.*; // Importa biblioteca para comunicação serial

Serial myPort; // Objeto Serial

// Variáveis para armazenar ângulo e distância
String angle = "";
String distance = "";
String data = "";
String noObject;
float pixsDistance;
int iAngle, iDistance;
int index1 = 0;
int index2 = 0;
PFont orcFont;

void setup() {
  size(1200, 700); // Define o tamanho da janela
  smooth();
  
  // *************** CONFIGURAÇÃO DA PORTA SERIAL ***************
  // ALTERADO PARA COM3 - use a porta do seu Arduino se for diferente
  myPort = new Serial(this, "COM3", 9600);
  myPort.bufferUntil('.'); // Lê os dados até encontrar um '.'
  // ***********************************************************
}

void draw() {
  fill(98, 245, 31);
  // Simula desfoque de movimento e fade
  noStroke();
  fill(0, 4);
  rect(0, 0, width, height - height * 0.065);

  fill(98, 245, 31); // Cor verde
  // Chama funções para desenhar o radar
  drawRadar();
  drawLine();
  drawObject();
  drawText();
}

void serialEvent(Serial myPort) {
  // Lê os dados da serial até o caractere '.'
  data = myPort.readStringUntil('.');
  data = data.substring(0, data.length() - 1);

  index1 = data.indexOf(","); // Encontra a vírgula que separa ângulo e distância
  angle = data.substring(0, index1); // Extrai o ângulo
  distance = data.substring(index1 + 1, data.length()); // Extrai a distância

  // Converte as strings para inteiros
  iAngle = int(angle);
  iDistance = int(distance);
}

void drawRadar() {
  pushMatrix();
  translate(width/2, height - height * 0.074); // Move a origem para a base do radar
  noFill();
  strokeWeight(2);
  stroke(98, 245, 31);
  // Desenha arcos concêntricos
  arc(0, 0, (width - width*0.0625), (width - width*0.0625), PI, TWO_PI);
  arc(0, 0, (width - width*0.27), (width - width*0.27), PI, TWO_PI);
  arc(0, 0, (width - width*0.479), (width - width*0.479), PI, TWO_PI);
  arc(0, 0, (width - width*0.687), (width - width*0.687), PI, TWO_PI);
  // Desenha linhas de ângulo
  line(-width/2, 0, width/2, 0);
  line(0, 0, (-width/2)*cos(radians(30)), (-width/2)*sin(radians(30)));
  line(0, 0, (-width/2)*cos(radians(60)), (-width/2)*sin(radians(60)));
  line(0, 0, (-width/2)*cos(radians(90)), (-width/2)*sin(radians(90)));
  line(0, 0, (-width/2)*cos(radians(120)), (-width/2)*sin(radians(120)));
  line(0, 0, (-width/2)*cos(radians(150)), (-width/2)*sin(radians(150)));
  popMatrix();
}

void drawObject() {
  pushMatrix();
  translate(width/2, height - height * 0.074); // Move a origem
  strokeWeight(9);
  stroke(255, 10, 10); // Cor vermelha para o objeto
  // Converte a distância em cm para pixels
  pixsDistance = iDistance * ((height - height * 0.1666) * 0.025);
  // Limita o alcance de visualização (ex.: 40 cm)
  if (iDistance < 40) {
    // Desenha uma linha na direção e distância do objeto
    line(pixsDistance * cos(radians(iAngle)), -pixsDistance * sin(radians(iAngle)), (width - width*0.505)*cos(radians(iAngle)), -(width - width*0.505)*sin(radians(iAngle)));
  }
  popMatrix();
}

void drawLine() {
  pushMatrix();
  strokeWeight(9);
  stroke(30, 250, 60); // Cor verde para a linha de varredura
  translate(width/2, height - height * 0.074); // Move a origem
  // Desenha a linha de varredura de acordo com o ângulo atual
  line(0, 0, (height - height * 0.12) * cos(radians(iAngle)), -(height - height * 0.12) * sin(radians(iAngle)));
  popMatrix();
}

void drawText() {
  pushMatrix();
  fill(0, 0, 0);
  noStroke();
  rect(0, height - height * 0.0648, width, height); // Retângulo para o texto inferior
  fill(98, 245, 31);
  textSize(25);
  // Textos de escala
  text("10cm", width - width*0.3854, height - height*0.0833);
  text("20cm", width - width*0.281, height - height*0.0833);
  text("30cm", width - width*0.177, height - height*0.0833);
  text("40cm", width - width*0.0729, height - height*0.0833);
  textSize(40);
  // Exibe ângulo e distância atuais
  text("Angle: " + iAngle + " °", width - width*0.48, height - height*0.0277);
  text("Distance: ", width - width*0.26, height - height*0.0277);
  if (iDistance < 40) {
    text("        " + iDistance + " cm", width - width*0.225, height - height*0.0277);
  }
  textSize(25);
  // Exibe se o objeto está no alcance
  if (iDistance > 40) {
    noObject = "Out of Range";
  } else {
    noObject = "In Range";
  }
  fill(98, 245, 60);
  text(noObject, width - width*0.575, height - height*0.0277);
  popMatrix();
}
