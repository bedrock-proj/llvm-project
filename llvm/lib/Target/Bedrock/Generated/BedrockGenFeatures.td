// Generated from the Bedrock specification. Do not edit.

def FeatureATOMIC : SubtargetFeature<"atomic", "HasATOMIC", "true", "CPUID ATOMIC", []>;

def HasATOMIC : Predicate<"Subtarget->hasATOMIC()">, AssemblerPredicate<(all_of FeatureATOMIC), "ATOMIC">;

def FeatureBF : SubtargetFeature<"bf", "HasBF", "true", "CPUID BF", []>;

def HasBF : Predicate<"Subtarget->hasBF()">, AssemblerPredicate<(all_of FeatureBF), "BF">;

def FeatureBIC : SubtargetFeature<"bic", "HasBIC", "true", "CPUID BIC", []>;

def HasBIC : Predicate<"Subtarget->hasBIC()">, AssemblerPredicate<(all_of FeatureBIC), "BIC">;

def FeatureCMPXCHGP : SubtargetFeature<"cmpxchgp", "HasCMPXCHGP", "true", "CPUID CMPXCHGP", []>;

def HasCMPXCHGP : Predicate<"Subtarget->hasCMPXCHGP()">, AssemblerPredicate<(all_of FeatureCMPXCHGP), "CMPXCHGP">;

def FeatureCRC : SubtargetFeature<"crc", "HasCRC", "true", "CPUID CRC", []>;

def HasCRC : Predicate<"Subtarget->hasCRC()">, AssemblerPredicate<(all_of FeatureCRC), "CRC">;

def FeatureLDSTP : SubtargetFeature<"ldstp", "HasLDSTP", "true", "CPUID LDSTP", []>;

def HasLDSTP : Predicate<"Subtarget->hasLDSTP()">, AssemblerPredicate<(all_of FeatureLDSTP), "LDSTP">;

def FeatureMADDSUB : SubtargetFeature<"maddsub", "HasMADDSUB", "true", "CPUID MADDSUB", []>;

def HasMADDSUB : Predicate<"Subtarget->hasMADDSUB()">, AssemblerPredicate<(all_of FeatureMADDSUB), "MADDSUB">;

def FeatureMOVACQREL : SubtargetFeature<"movacqrel", "HasMOVACQREL", "true", "CPUID MOVACQREL", []>;

def HasMOVACQREL : Predicate<"Subtarget->hasMOVACQREL()">, AssemblerPredicate<(all_of FeatureMOVACQREL), "MOVACQREL">;

def FeatureREVBIT : SubtargetFeature<"revbit", "HasREVBIT", "true", "CPUID REVBIT", []>;

def HasREVBIT : Predicate<"Subtarget->hasREVBIT()">, AssemblerPredicate<(all_of FeatureREVBIT), "REVBIT">;

def FeatureSPECFENCE : SubtargetFeature<"specfence", "HasSPECFENCE", "true", "CPUID SPECFENCE", []>;

def HasSPECFENCE : Predicate<"Subtarget->hasSPECFENCE()">, AssemblerPredicate<(all_of FeatureSPECFENCE), "SPECFENCE">;

def FeatureCFI : SubtargetFeature<"cfi", "HasCFI", "true", "CPUID CFI", []>;

def HasCFI : Predicate<"Subtarget->hasCFI()">, AssemblerPredicate<(all_of FeatureCFI), "CFI">;

def FeatureFP : SubtargetFeature<"fp", "HasFP", "true", "CPUID FP", []>;

def HasFP : Predicate<"Subtarget->hasFP()">, AssemblerPredicate<(all_of FeatureFP), "FP">;

def FeatureFPTRANSA : SubtargetFeature<"fptransa", "HasFPTRANSA", "true", "CPUID FPTRANSA", [FeatureFP]>;

def HasFPTRANSA : Predicate<"Subtarget->hasFPTRANSA()">, AssemblerPredicate<(all_of FeatureFPTRANSA), "FPTRANSA">;

def FeatureVECTOR : SubtargetFeature<"vector", "HasVECTOR", "true", "CPUID VECTOR", []>;

def HasVECTOR : Predicate<"Subtarget->hasVECTOR()">, AssemblerPredicate<(all_of FeatureVECTOR), "VECTOR">;

def FeatureVECTORFP : SubtargetFeature<"vectorfp", "HasVECTORFP", "true", "CPUID VECTORFP", [FeatureVECTOR, FeatureFP]>;

def HasVECTORFP : Predicate<"Subtarget->hasVECTORFP()">, AssemblerPredicate<(all_of FeatureVECTORFP), "VECTORFP">;

def FeatureWAIT : SubtargetFeature<"wait", "HasWAIT", "true", "CPUID WAIT", []>;

def HasWAIT : Predicate<"Subtarget->hasWAIT()">, AssemblerPredicate<(all_of FeatureWAIT), "WAIT">;

def FeatureFP16_CONVERT : SubtargetFeature<"fp16-convert", "HasFP16_CONVERT", "true", "CPUID FP16_CONVERT", []>;

def HasFP16_CONVERT : Predicate<"Subtarget->hasFP16_CONVERT()">, AssemblerPredicate<(all_of FeatureFP16_CONVERT), "FP16_CONVERT">;
