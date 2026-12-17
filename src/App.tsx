import { motion } from "motion/react";

export default function App() {
  return (
    <motion.main
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      transition={{ duration: 0.2 }}
      className="flex min-h-screen items-center justify-center bg-neutral-900 text-white"
    >
      <p className="text-sm text-neutral-400">
        App del socio — se arma en la Fase 1.
      </p>
    </motion.main>
  );
}
