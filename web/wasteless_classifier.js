window.wastelessClassifier = {
  model: null,
  loading: null,
  async classify(dataUrl) {
    if (!this.loading) {
      this.loading = new Promise((resolve, reject) => {
        const tf = document.createElement('script');
        tf.src = 'https://cdn.jsdelivr.net/npm/@tensorflow/tfjs@4.22.0/dist/tf.min.js';
        tf.onload = () => {
          const net = document.createElement('script');
          net.src = 'https://cdn.jsdelivr.net/npm/@tensorflow-models/mobilenet@2.1.1';
          net.onload = resolve;
          net.onerror = reject;
          document.head.appendChild(net);
        };
        tf.onerror = reject;
        document.head.appendChild(tf);
      });
    }
    await this.loading;
    if (!this.model) this.model = await mobilenet.load({version: 2, alpha: 0.5});
    const image = new Image();
    image.src = dataUrl;
    await new Promise((resolve, reject) => { image.onload = resolve; image.onerror = reject; });
    const predictions = await this.model.classify(image, 5);
    const rules = [
      ['Textile', /jersey|shirt|t-shirt|sweatshirt|jean|denim|fabric|wool|sock|suit|coat|dress|garment|jeans|cardigan|pajama|swimming trunk/],
      ['Plastic', /water bottle|pop bottle|plastic bag|plastic|milk can|sunscreen|pill bottle/],
      ['Paper', /carton|envelope|book jacket|comic book|paper|cardboard|menu|newspaper/],
      ['Glass', /wine bottle|beer bottle|goblet|jar|vase|glass bottle/],
      ['Metal', /can opener|tin can|metal|soda can|beer can|aluminum/],
      ['Organic', /banana|lemon|orange|apple|broccoli|cucumber|food|vegetable|fruit/],
      ['Electronics', /cellular telephone|remote control|laptop|computer|mouse|keyboard|modem|monitor|screen|headphone/]
    ];
    for (const prediction of predictions) {
      const found = rules.find(([, pattern]) => pattern.test(prediction.className.toLowerCase()));
      if (found) return `${found[0]}|${prediction.className}|${prediction.probability}`;
    }
    return `Other|${predictions[0]?.className || 'Unclear object'}|${predictions[0]?.probability || 0}`;
  }
};
