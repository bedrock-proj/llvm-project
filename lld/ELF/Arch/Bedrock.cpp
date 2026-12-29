//===- Bedrock.cpp --------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "OutputSections.h"
#include "Symbols.h"
#include "SyntheticSections.h"
#include "Target.h"
#include "llvm/BinaryFormat/BedrockForms.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/Support/Endian.h"
#include "llvm/Support/LEB128.h"

using namespace llvm;
using namespace llvm::support::endian;
using namespace llvm::ELF;
using namespace lld;
using namespace lld::elf;

namespace {
class Bedrock final : public TargetInfo {
public:
  Bedrock(Ctx &);
  uint32_t calcEFlags() const override;
  void checkProgramHeaders(
      ArrayRef<std::unique_ptr<PhdrEntry>> phdrs) const override;
  RelType getDynRel(RelType type) const override;
  RelExpr getRelExpr(RelType type, const Symbol &s,
                     const uint8_t *loc) const override;
  void scanSection(InputSectionBase &sec) override;
  void relocate(uint8_t *loc, const Relocation &rel,
                uint64_t val) const override;
  bool relaxOnce(int pass) const override;
  void finalizeRelax(int passes) const override;
  void relocateAlloc(InputSection &sec, uint8_t *buf) const override;
  bool synthesizeAlign(uint64_t &dot, InputSection *sec) override;
  void writeGotPltHeader(uint8_t *buf) const override;
  void writeGotPlt(uint8_t *buf, const Symbol &) const override;
  void writeIgotPlt(uint8_t *buf, const Symbol &) const override;
  void writePlt(uint8_t *buf, const Symbol &sym,
                uint64_t pltEntryAddr) const override;
  int64_t getImplicitAddend(const uint8_t *buf, RelType type) const override;

private:
  // For -r: the first input section with a mark of the output section, and the
  // paddings between the input sections after it.
  InputSection *baseSec = nullptr;
  SmallVector<std::pair<uint64_t, uint64_t>, 0> synthesizedAligns;
};
} // namespace

Bedrock::Bedrock(Ctx &ctx) : TargetInfo(ctx) {
  copyRel = R_BEDROCK_COPY;
  gotRel = R_BEDROCK_GLOB_DAT;
  pltRel = R_BEDROCK_JUMP_SLOT;
  relativeRel = R_BEDROCK_RELATIVE;
  iRelativeRel = R_BEDROCK_IRELATIVE;
  symbolicRel = R_BEDROCK_ABS64;
  tlsDescRel = R_BEDROCK_TLSDESC;
  tlsGotRel = R_BEDROCK_TLS_OFFSET64;
  gotBaseSymInGotPlt = true;
  gotSectionAlignment = 16;
  gotPltHeaderEntriesNum = 3;
  pltHeaderSize = 0;
  defaultImageBase = 0x10000;
  trapInstr = {0x00, 0x00, 0x00, 0x00};

#define BEDROCK_LLD_ORDINARY_PLT_ENTRY_ALIGNMENT_BYTES(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_ENTRY_SIZE_BYTES(VALUE)                       \
  pltEntrySize = VALUE;                                                        \
  ipltEntrySize = VALUE;
#define BEDROCK_LLD_ORDINARY_PLT_GOT_SLOT_ALIGNMENT_BYTES(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_GOT_SLOT_PUBLICATION(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_GOT_SLOT_SIZE_BYTES(VALUE)                    \
  gotEntrySize = VALUE;
#define BEDROCK_LLD_ORDINARY_PLT_LAYOUT_INSTRUCTION_OFFSET_BYTES(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_LAYOUT_PADDING_BYTE(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_LAYOUT_PADDING_OFFSET_BYTES(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_LAYOUT_PADDING_SIZE_BYTES(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_LAYOUT_RELOCATION_ADDEND(VALUE)
#define BEDROCK_LLD_ORDINARY_PLT_LAYOUT_RELOCATION_FIELD_OFFSET_BYTES(VALUE)
#define BEDROCK_LLD_LINKAGE_PROPERTY_ORDINARY_PLT(PROPERTY, VALUE)             \
  BEDROCK_LLD_ORDINARY_PLT_##PROPERTY(VALUE)
#define BEDROCK_LLD_LINKAGE_PROPERTY_TLSDESC_CALL(PROPERTY, VALUE)
#define BEDROCK_ELF_LINKAGE_PROPERTY(PROTOCOL, PROPERTY, VALUE)                \
  BEDROCK_LLD_LINKAGE_PROPERTY_##PROTOCOL(PROPERTY, VALUE)

#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_ALIGNMENT_BYTES(VALUE)                  \
  tlsDescEntryAlignment = VALUE;
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_0_ID(VALUE)
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_0_OFFSET_BYTES(VALUE)
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_0_TYPE(VALUE)
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_1_ID(VALUE)
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_1_OFFSET_BYTES(VALUE)
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_1_TYPE(VALUE)
#define BEDROCK_LLD_TLSDESC_DESCRIPTOR_SIZE_BYTES(VALUE)
#define BEDROCK_LLD_TLS_PROPERTY_TLSDESC(PROPERTY, VALUE)                      \
  BEDROCK_LLD_TLSDESC_##PROPERTY(VALUE)
#define BEDROCK_ELF_TLS_PROPERTY(MODEL, PROPERTY, VALUE)                       \
  BEDROCK_LLD_TLS_PROPERTY_##MODEL(PROPERTY, VALUE)
#include "llvm/BinaryFormat/BedrockGenELFABI.inc"
#undef BEDROCK_ELF_TLS_PROPERTY
#undef BEDROCK_LLD_TLS_PROPERTY_TLSDESC
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_ALIGNMENT_BYTES
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_0_ID
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_0_OFFSET_BYTES
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_0_TYPE
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_1_ID
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_1_OFFSET_BYTES
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_FIELDS_1_TYPE
#undef BEDROCK_LLD_TLSDESC_DESCRIPTOR_SIZE_BYTES
#undef BEDROCK_ELF_LINKAGE_PROPERTY
#undef BEDROCK_LLD_LINKAGE_PROPERTY_ORDINARY_PLT
#undef BEDROCK_LLD_LINKAGE_PROPERTY_TLSDESC_CALL
#undef BEDROCK_LLD_ORDINARY_PLT_ENTRY_ALIGNMENT_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_ENTRY_SIZE_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_GOT_SLOT_ALIGNMENT_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_GOT_SLOT_PUBLICATION
#undef BEDROCK_LLD_ORDINARY_PLT_GOT_SLOT_SIZE_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_LAYOUT_INSTRUCTION_OFFSET_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_LAYOUT_PADDING_BYTE
#undef BEDROCK_LLD_ORDINARY_PLT_LAYOUT_PADDING_OFFSET_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_LAYOUT_PADDING_SIZE_BYTES
#undef BEDROCK_LLD_ORDINARY_PLT_LAYOUT_RELOCATION_ADDEND
#undef BEDROCK_LLD_ORDINARY_PLT_LAYOUT_RELOCATION_FIELD_OFFSET_BYTES
}

// LEA.Q [PC + disp], R0 with a displacement of 0, and CALL [R0]. They are the
// TLSDESC sequence.
static SmallVector<uint8_t, 17> getTlsDescLea(unsigned fieldSize) {
  SmallVector<uint8_t, 2> descriptor;
  uint8_t ea = BedrockISA::encodeEA(BedrockISA::EAForm::EA_PCDISP,
                                    {{'d', Log2_32(fieldSize)}}, descriptor);
  SmallVector<uint8_t, 8> field(fieldSize, 0);
  return BedrockISA::encodeForm(BedrockISA::Form::LEA_ea_reg,
                                {{'z', 3}, {'d', 0}, {'e', ea}}, field);
}

static SmallVector<uint8_t, 17> getTlsDescCall() {
  SmallVector<uint8_t, 2> descriptor;
  uint8_t ea =
      BedrockISA::encodeEA(BedrockISA::EAForm::EA_GPR, {{'r', 0}}, descriptor);
  return BedrockISA::encodeForm(BedrockISA::Form::CALL_ea, {{'e', ea}});
}

static uint32_t getEFlags(ELFFileBase *file) {
  return file->getObj<object::ELF64LE>().getHeader().e_flags;
}

uint32_t Bedrock::calcEFlags() const {
  if (ctx.arg.androidPackDynRelocs || ctx.arg.relrPackDynRelocs)
    ErrAlways(ctx) << "Bedrock ELF permits only unpacked SHT_RELA dynamic "
                      "relocations";

  auto checkHeader = [&](ELFFileBase *file) {
    const object::ELF64LE::Ehdr &hdr =
        file->getObj<object::ELF64LE>().getHeader();
    if (hdr.e_ident[EI_VERSION] != EV_CURRENT)
      ErrAlways(ctx) << file << ": unrecognized ELF identification version: "
                     << static_cast<unsigned>(hdr.e_ident[EI_VERSION]);
    if (hdr.e_version != EV_CURRENT)
      ErrAlways(ctx) << file << ": unrecognized ELF header version: "
                     << hdr.e_version;
    if (file->osabi != ELFOSABI_NONE)
      ErrAlways(ctx) << file << ": unrecognized ELF OSABI: "
                     << static_cast<unsigned>(file->osabi);
    if (file->abiVersion != 0)
      ErrAlways(ctx) << file
                     << ": unrecognized ELF ABI version: "
                     << static_cast<unsigned>(file->abiVersion);
    if (uint32_t flags = getEFlags(file))
      ErrAlways(ctx) << file << ": unrecognized e_flags: " << flags;
    if (hdr.e_type == ET_REL && hdr.e_entry != 0)
      ErrAlways(ctx) << file << ": ET_REL e_entry must be zero";
    if (hdr.e_type == ET_DYN && hdr.e_entry != 0)
      ErrAlways(ctx) << file << ": shared-object ET_DYN e_entry must be zero";
    if (hdr.e_ehsize != sizeof(object::ELF64LE::Ehdr))
      ErrAlways(ctx) << file << ": invalid e_ehsize: " << hdr.e_ehsize;
    if (hdr.e_shentsize != sizeof(object::ELF64LE::Shdr))
      ErrAlways(ctx) << file << ": invalid e_shentsize: " << hdr.e_shentsize;
    object::ELFFile<object::ELF64LE> obj =
        file->getObj<object::ELF64LE>();
    for (const object::ELF64LE::Shdr &sec :
         file->getELFShdrs<object::ELF64LE>()) {
      if (sec.sh_type == SHT_REL || sec.sh_type == SHT_RELR ||
          sec.sh_type == SHT_CREL || sec.sh_type == SHT_ANDROID_REL ||
          sec.sh_type == SHT_ANDROID_RELA ||
          sec.sh_type == SHT_ANDROID_RELR)
        ErrAlways(ctx) << file
                       << ": only SHT_RELA relocation sections are permitted";
      if (sec.sh_type == SHT_RELA) {
        StringRef name = CHECK2(obj.getSectionName(sec), file);
        if (!name.starts_with(".rela"))
          ErrAlways(ctx) << file << ": SHT_RELA section name must begin with "
                         << ".rela: " << name;
      }
    }
    for (const object::ELF64LE::Sym &sym :
         file->getELFSyms<object::ELF64LE>())
      if (sym.st_other & 0xfc)
        ErrAlways(ctx) << file << ": reserved symbol st_other bits are nonzero: "
                       << static_cast<unsigned>(sym.st_other);
  };
  for (ELFFileBase *file : ctx.objectFiles)
    checkHeader(file);
  for (ELFFileBase *file : ctx.sharedFiles)
    checkHeader(file);
  return 0;
}

void Bedrock::checkProgramHeaders(
    ArrayRef<std::unique_ptr<PhdrEntry>> phdrs) const {
  for (const std::unique_ptr<PhdrEntry> &phdr : phdrs) {
    if (phdr->p_type != PT_LOAD)
      continue;
    if (!(phdr->p_flags & PF_R))
      ErrAlways(ctx) << "Bedrock PT_LOAD segment must set PF_R";
    if (phdr->p_align < 4096)
      ErrAlways(ctx) << "Bedrock PT_LOAD segment alignment " << phdr->p_align
                     << " is below the 4096-byte minimum";
  }
}

RelType Bedrock::getDynRel(RelType type) const {
  return type == symbolicRel ? type : R_BEDROCK_NONE;
}

int64_t Bedrock::getImplicitAddend(const uint8_t *buf, RelType type) const {
  switch (type) {
  case R_BEDROCK_NONE:
  case R_BEDROCK_COPY:
  case R_BEDROCK_RELATIVE:
  case R_BEDROCK_GLOB_DAT:
  case R_BEDROCK_JUMP_SLOT:
  case R_BEDROCK_IRELATIVE:
    return 0;
  case R_BEDROCK_TLSDESC:
    return read64le(buf + 8);
  default:
    return TargetInfo::getImplicitAddend(buf, type);
  }
}

RelExpr Bedrock::getRelExpr(RelType type, const Symbol &s,
                            const uint8_t *loc) const {
#define BEDROCK_LLD_RELOC_EXPR_NONE R_NONE
#define BEDROCK_LLD_RELOC_EXPR_ABS R_ABS
#define BEDROCK_LLD_RELOC_EXPR_PC R_PC
#define BEDROCK_LLD_RELOC_EXPR_SECTION_REL RE_BEDROCK_SECTION_REL
#define BEDROCK_LLD_RELOC_EXPR_PLT_PC R_PLT_PC
#define BEDROCK_LLD_RELOC_EXPR_PLT R_PLT
#define BEDROCK_LLD_RELOC_EXPR_GOT R_GOT
#define BEDROCK_LLD_RELOC_EXPR_GOT_PC R_GOT_PC
#define BEDROCK_LLD_RELOC_EXPR_GOTPLTREL R_GOTPLTREL
#define BEDROCK_LLD_RELOC_EXPR_GOTPLTONLY_PC R_GOTPLTONLY_PC
#define BEDROCK_LLD_RELOC_EXPR_TPREL R_TPREL
#define BEDROCK_LLD_RELOC_EXPR_TLSDESC_PC R_TLSDESC_PC
#define BEDROCK_LLD_RELOC_EXPR_TLSDESC_CALL R_TLSDESC_CALL
#define BEDROCK_LLD_RELOC_EXPR_TLSDESC R_TLSDESC
#define BEDROCK_LLD_RELOC_EXPR_RELAX_HINT R_RELAX_HINT
#define BEDROCK_LLD_RELOC_EXPR_DIFFERENCE RE_RISCV_ADD
#define BEDROCK_ELF_RELOCATION(NAME, VALUE, FAMILY, RESULT_KIND, WIDTH,        \
                               IS_SIGNED, LLD_EXPRESSION, CALCULATION, FIELD)  \
  case NAME:                                                                   \
    return BEDROCK_LLD_RELOC_EXPR_##LLD_EXPRESSION;
  switch (type) {
#include "llvm/BinaryFormat/BedrockGenELFABI.inc"
  }
  llvm_unreachable("unknown Bedrock relocation");
#undef BEDROCK_ELF_RELOCATION
#undef BEDROCK_LLD_RELOC_EXPR_NONE
#undef BEDROCK_LLD_RELOC_EXPR_ABS
#undef BEDROCK_LLD_RELOC_EXPR_PC
#undef BEDROCK_LLD_RELOC_EXPR_SECTION_REL
#undef BEDROCK_LLD_RELOC_EXPR_PLT_PC
#undef BEDROCK_LLD_RELOC_EXPR_PLT
#undef BEDROCK_LLD_RELOC_EXPR_GOT
#undef BEDROCK_LLD_RELOC_EXPR_GOT_PC
#undef BEDROCK_LLD_RELOC_EXPR_GOTPLTREL
#undef BEDROCK_LLD_RELOC_EXPR_GOTPLTONLY_PC
#undef BEDROCK_LLD_RELOC_EXPR_TPREL
#undef BEDROCK_LLD_RELOC_EXPR_TLSDESC_PC
#undef BEDROCK_LLD_RELOC_EXPR_TLSDESC_CALL
#undef BEDROCK_LLD_RELOC_EXPR_TLSDESC
#undef BEDROCK_LLD_RELOC_EXPR_RELAX_HINT
#undef BEDROCK_LLD_RELOC_EXPR_DIFFERENCE
}

void Bedrock::scanSection(InputSectionBase &sec) {
  using ELFT = object::ELF64LE;
  using Elf_Rela = ELFT::Rela;
  Relocs<Elf_Rela> relas = sec.relsOrRelas<ELFT>().relas;
  ArrayRef<uint8_t> content = sec.content();

  auto report = [&](uint64_t offset, const Twine &message) {
    Err(ctx) << sec.getLocation(offset) << ": " << message;
  };
  auto getSymbol = [&](const Elf_Rela &rel) -> Symbol & {
    return sec.getFile<ELFT>()->getSymbol(rel.getSymbol(false));
  };
  auto checkTlsSymbol = [&](const Elf_Rela &rel) {
    Symbol &sym = getSymbol(rel);
    if (!sym.isTls())
      report(rel.r_offset, "TLSDESC relocation requires an STT_TLS symbol");
    if (sym.isUndefWeak())
      report(rel.r_offset,
             "TLSDESC relocation cannot leave a weak TLS symbol unresolved");
    if (!ctx.arg.shared && ctx.arg.dynamicLinker.empty() &&
        (sym.isUndefined() || sym.isPreemptible))
      report(rel.r_offset,
             "TLSDESC relocation cannot remain unresolved in an executable "
             "without a runtime loader");
  };

  for (const Elf_Rela &rel : relas) {
    RelType type = rel.getType(false);
    bool isAddr32 = type == R_BEDROCK_TLSDESC_GOTPCREL32S;
    bool isAddr64 = type == R_BEDROCK_TLSDESC_GOTPCREL64;
    if (isAddr32 || isAddr64) {
      checkTlsSymbol(rel);
      uint64_t fieldSize = isAddr32 ? 4 : 8;
      SmallVector<uint8_t, 17> lea = getTlsDescLea(fieldSize);
      SmallVector<uint8_t, 17> call = getTlsDescCall();
      uint64_t fieldOffset = lea.size() - fieldSize;
      if (rel.r_addend != static_cast<int64_t>(fieldOffset))
        report(rel.r_offset, "TLSDESC GOTPCREL relocation addend must be " +
                                 Twine(fieldOffset));

      uint64_t callOffset = rel.r_offset + fieldSize;
      const Elf_Rela *marker = nullptr;
      for (const Elf_Rela &candidate : relas)
        if (candidate.r_offset == callOffset &&
            candidate.getType(false) == R_BEDROCK_TLSDESC_CALL) {
          if (marker)
            report(callOffset, "duplicate TLSDESC call marker");
          marker = &candidate;
        }
      if (!marker) {
        report(rel.r_offset,
               "TLSDESC GOTPCREL relocation is not followed by a call marker");
      } else {
        if (marker->getSymbol(false) != rel.getSymbol(false))
          report(callOffset,
                 "TLSDESC relocation pair must name the same TLS symbol");
        if (marker->r_addend != 0)
          report(callOffset, "TLSDESC call marker addend must be zero");
      }

      bool inBounds = rel.r_offset >= fieldOffset &&
                      callOffset + call.size() <= content.size();
      if (!inBounds ||
          content.slice(rel.r_offset - fieldOffset, fieldOffset) !=
              ArrayRef(lea).take_front(fieldOffset) ||
          content.slice(callOffset, call.size()) != ArrayRef(call))
        report(rel.r_offset,
               "TLSDESC relocations require the canonical LEA.Q/CALL R0 "
               "sequence");
      continue;
    }

    if (type == R_BEDROCK_TLSDESC_CALL) {
      checkTlsSymbol(rel);
      if (rel.r_addend != 0)
        report(rel.r_offset, "TLSDESC call marker addend must be zero");
      bool hasAddressRelocation = false;
      for (const Elf_Rela &candidate : relas) {
        RelType candidateType = candidate.getType(false);
        hasAddressRelocation |=
            (candidateType == R_BEDROCK_TLSDESC_GOTPCREL32S &&
             candidate.r_offset + 4 == rel.r_offset) ||
            (candidateType == R_BEDROCK_TLSDESC_GOTPCREL64 &&
             candidate.r_offset + 8 == rel.r_offset);
      }
      if (!hasAddressRelocation)
        report(rel.r_offset,
               "TLSDESC call marker has no immediately preceding address "
               "relocation");
      continue;
    }

    if (type == R_BEDROCK_TLSDESC) {
      checkTlsSymbol(rel);
      if (rel.r_addend != 0)
        report(rel.r_offset, "TLSDESC relocation addend must be zero");
      if (sec.addralign < 16 || rel.r_offset % 16 != 0)
        report(rel.r_offset,
               "TLSDESC relocation requires a 16-byte-aligned descriptor");
    }
  }

  TargetInfo::scanSection(sec);
}

// A transfer to a relative target. All widths of the target are one instruction.
struct Transfer {
  // The forms with a payload, and with the target in the header.
  BedrockISA::Form form;
  std::optional<BedrockISA::Form> shortForm;
  uint64_t cond;
};

static unsigned getFieldBits(RelType type) {
  switch (type) {
  case R_BEDROCK_BRDISP8S:
    return 8;
  case R_BEDROCK_BRDISP16S:
  case R_BEDROCK_CALL16S:
  case R_BEDROCK_PLT16S:
    return 16;
  case R_BEDROCK_CALL19S:
  case R_BEDROCK_PLT19S:
    return 19;
  case R_BEDROCK_BRDISP32S:
  case R_BEDROCK_CALL32S:
  case R_BEDROCK_PLT32S:
    return 32;
  default:
    return 0;
  }
}

// The bytes from the place of the relocation to the end of the field.
static unsigned getFieldBytes(RelType type) {
  return divideCeil(getFieldBits(type), 8);
}

// If the target is in the header. The field then ends with the instruction.
static bool isInHeader(unsigned fieldBits) {
  return fieldBits == 8 || fieldBits == 19;
}

// The relocations of the narrower fields that the transfer has, from the
// narrowest.
static ArrayRef<uint32_t> getNarrowerTypes(RelType type,
                                           const Transfer &transfer) {
  static const uint32_t branch[] = {R_BEDROCK_BRDISP8S, R_BEDROCK_BRDISP16S};
  static const uint32_t call[] = {R_BEDROCK_CALL19S};
  static const uint32_t callIf[] = {R_BEDROCK_CALL16S};
  static const uint32_t plt[] = {R_BEDROCK_PLT19S};
  static const uint32_t pltIf[] = {R_BEDROCK_PLT16S};
  switch (type) {
  case R_BEDROCK_BRDISP16S:
    return ArrayRef(branch).take_front(1);
  case R_BEDROCK_BRDISP32S:
    return branch;
  case R_BEDROCK_CALL32S:
    return transfer.shortForm ? call : callIf;
  case R_BEDROCK_PLT32S:
    return transfer.shortForm ? plt : pltIf;
  default:
    return {};
  }
}

static SmallVector<uint8_t, 17> encodeTransfer(const Transfer &transfer,
                                               RelType type) {
  if (isInHeader(getFieldBits(type)))
    return BedrockISA::encodeForm(*transfer.shortForm,
                                  {{'c', transfer.cond}, {'i', 0}});
  SmallVector<uint8_t, 4> field(getFieldBytes(type), 0);
  return BedrockISA::encodeForm(
      transfer.form, {{'c', transfer.cond}, {'z', field.size() == 4}}, field);
}

// The transfer that has its target field at an offset. A length that LEN gives
// is not the length of the encoding here, and there is no result.
static std::optional<Transfer> getTransfer(ArrayRef<uint8_t> content,
                                           const Relocation &rel) {
  using BedrockISA::Form;
  static const Transfer branches[] = {{Form::JMP_rel, Form::JMP_rel_b, 0},
                                      {Form::Jcc_rel, Form::Jcc_rel_b, 0}};
  static const Transfer calls[] = {{Form::CALL_rel, Form::CALL_rel19, 0},
                                   {Form::CALLcc_rel, std::nullopt, 0}};
  const unsigned fieldBytes = getFieldBytes(rel.type);
  const bool isBranch =
      rel.type == R_BEDROCK_BRDISP16S || rel.type == R_BEDROCK_BRDISP32S;
  for (Transfer transfer : isBranch ? ArrayRef(branches) : ArrayRef(calls)) {
    const uint64_t opcodeBytes = BedrockISA::getOpcodeBytes(transfer.form);
    if (rel.offset < opcodeBytes || rel.offset + fieldBytes > content.size())
      continue;
    ArrayRef<uint8_t> inst = content.slice(rel.offset - opcodeBytes);
    std::optional<uint64_t> bits = BedrockISA::matchForm(transfer.form, inst);
    if (!bits)
      continue;
    transfer.cond = BedrockISA::extractField(
        BedrockISA::getPattern(transfer.form), *bits, 'c');
    if (inst.take_front(opcodeBytes) ==
        ArrayRef(encodeTransfer(transfer, rel.type)).take_front(opcodeBytes))
      return transfer;
  }
  return std::nullopt;
}

// If R_BEDROCK_RELAX marks a relocation.
static bool isMarked(ArrayRef<Relocation> relocs, size_t i) {
  return i + 1 != relocs.size() && relocs[i + 1].type == R_BEDROCK_RELAX &&
         relocs[i + 1].offset == relocs[i].offset;
}

// The bytes of padding that an alignment does not need.
static uint64_t getExcessPadding(Ctx &ctx, const InputSection &sec,
                                 const Relocation &rel, uint64_t loc) {
  const uint64_t align = NextPowerOf2(rel.addend);
  const uint64_t needed = alignTo(loc, align) - loc;
  if (needed <= static_cast<uint64_t>(rel.addend))
    return rel.addend - needed;
  Err(ctx) << sec.getLocation(rel.offset) << ": " << rel.type << " has "
           << rel.addend << " bytes of padding for an alignment of " << align
           << " bytes and needs " << needed;
  return 0;
}

static bool relaxBedrockSection(Ctx &ctx, int pass, InputSection &sec) {
  MutableArrayRef<Relocation> relocs = sec.relocs();
  RelaxAux &aux = *sec.relaxAux;
  ArrayRef<SymbolAnchor> anchors = ArrayRef(aux.anchors);
  uint64_t delta = 0, previousDelta = 0;
  bool changed = false;

  std::fill_n(aux.relocTypes.get(), relocs.size(), R_BEDROCK_NONE);
  for (auto [index, rel] : llvm::enumerate(relocs)) {
    uint32_t &currentDelta = aux.relocDeltas[index];
    const uint64_t previousRemove = currentDelta - previousDelta;
    previousDelta = currentDelta;
    const uint64_t fieldVA = sec.getVA() + rel.offset - delta;
    uint64_t remove = 0;
    if (rel.type == R_BEDROCK_ALIGN) {
      remove = getExcessPadding(ctx, sec, rel, fieldVA);
    } else if (ctx.arg.relax && isMarked(relocs, index)) {
      std::optional<Transfer> transfer;
      if (getFieldBits(rel.type) > 8)
        transfer = getTransfer(sec.content(), rel);
      if (transfer) {
        const int64_t distance =
            static_cast<int64_t>(sec.getRelocTargetVA(ctx, rel, fieldVA));
        const size_t size =
            encodeTransfer(*transfer, rel.type).size();
        for (uint32_t type : getNarrowerTypes(rel.type, *transfer)) {
          const uint64_t saved = size - encodeTransfer(*transfer, type).size();
          // After some passes an instruction only becomes longer, so that the
          // passes end.
          if (!isIntN(getFieldBits(type), distance) ||
              (pass >= 4 && saved > previousRemove))
            continue;
          remove = saved;
          aux.relocTypes[index] = type;
          break;
        }
      }
    }

    for (; !anchors.empty() && anchors.front().offset <= rel.offset;
         anchors = anchors.drop_front()) {
      const SymbolAnchor &anchor = anchors.front();
      if (anchor.end)
        anchor.d->size = anchor.offset - delta - anchor.d->value;
      else
        anchor.d->value = anchor.offset - delta;
    }

    delta += remove;
    if (currentDelta != delta) {
      currentDelta = delta;
      changed = true;
    }
  }

  for (const SymbolAnchor &anchor : anchors) {
    if (anchor.end)
      anchor.d->size = anchor.offset - delta - anchor.d->value;
    else
      anchor.d->value = anchor.offset - delta;
  }
  if (!isUInt<32>(delta))
    Err(ctx) << "section size decrease is too large: " << delta;
  sec.bytesDropped = delta;
  return changed;
}

bool Bedrock::relaxOnce(int pass) const {
  if (pass == 0)
    initSymbolAnchors(ctx);

  SmallVector<InputSection *, 0> storage;
  bool changed = false;
  for (OutputSection *osec : ctx.outputSections) {
    if (!(osec->flags & SHF_EXECINSTR))
      continue;
    for (InputSection *sec : getInputSections(*osec, storage))
      if (sec->relaxAux && sec->relaxAux->relocDeltas)
        changed |= relaxBedrockSection(ctx, pass, *sec);
  }
  return changed;
}

void Bedrock::finalizeRelax(int passes) const {
  SmallVector<InputSection *, 0> storage;
  for (OutputSection *osec : ctx.outputSections) {
    if (!(osec->flags & SHF_EXECINSTR))
      continue;
    for (InputSection *sec : getInputSections(*osec, storage)) {
      if (!sec->relaxAux || !sec->relaxAux->relocDeltas)
        continue;

      RelaxAux &aux = *sec->relaxAux;
      MutableArrayRef<Relocation> relocs = sec->relocs();
      ArrayRef<uint8_t> old = sec->content();
      size_t newSize = old.size() - aux.relocDeltas[relocs.size() - 1];
      uint8_t *newContent = ctx.bAlloc.Allocate<uint8_t>(newSize);
      uint8_t *out = newContent;
      uint64_t oldOffset = 0;
      uint32_t delta = 0;

      auto copyTo = [&](uint64_t offset) {
        out = llvm::copy(old.slice(oldOffset, offset - oldOffset), out);
        oldOffset = offset;
      };
      for (auto [index, rel] : llvm::enumerate(relocs)) {
        const uint32_t remove = aux.relocDeltas[index] - delta;
        const uint32_t before = delta;
        delta = aux.relocDeltas[index];
        const RelType newType = aux.relocTypes[index];
        if (newType != R_BEDROCK_NONE) {
          Transfer transfer = *getTransfer(old, rel);
          const uint64_t opcodeBytes =
              BedrockISA::getOpcodeBytes(transfer.form);
          copyTo(rel.offset - opcodeBytes);
          SmallVector<uint8_t, 17> inst =
              encodeTransfer(transfer, newType);
          out = llvm::copy(inst, out);
          oldOffset = rel.offset + getFieldBytes(rel.type);
          // The field moves with the opcode, and so does its addend.
          const int64_t moved =
              opcodeBytes - (inst.size() - getFieldBytes(newType));
          rel.offset -= moved;
          rel.addend -= moved;
          rel.type = newType;
        } else if (rel.type == R_BEDROCK_ALIGN) {
          copyTo(rel.offset + rel.addend - remove);
          oldOffset += remove;
        }
        // A mark stays at the place of the relocation before it.
        if (rel.type == R_BEDROCK_RELAX && index)
          rel.offset = relocs[index - 1].offset;
        else
          rel.offset -= before;
      }
      copyTo(old.size());

      sec->content_ = newContent;
      sec->size = newSize;
      sec->bytesDropped = 0;
    }
  }
}

void Bedrock::relocateAlloc(InputSection &sec, uint8_t *buf) const {
  const uint64_t secAddr = sec.getOutputSection()->addr + sec.outSecOff;
  ArrayRef<Relocation> relocs = sec.relocs();
  for (size_t i = 0, size = relocs.size(); i != size; ++i) {
    const Relocation &rel = relocs[i];
    if (rel.expr == R_RELAX_HINT)
      continue;
    uint8_t *loc = buf + rel.offset;
    if (rel.type != R_BEDROCK_SET_ULEB128) {
      relocate(loc, rel, sec.getRelocTargetVA(ctx, rel, secAddr + rel.offset));
      continue;
    }
    if (i + 1 == size || relocs[i + 1].type != R_BEDROCK_SUB_ULEB128 ||
        relocs[i + 1].offset != rel.offset) {
      Err(ctx) << sec.getLocation(rel.offset)
               << ": R_BEDROCK_SET_ULEB128 not paired with "
                  "R_BEDROCK_SUB_ULEB128";
      return;
    }
    const Relocation &sub = relocs[++i];
    const uint64_t val =
        rel.sym->getVA(ctx, rel.addend) - sub.sym->getVA(ctx, sub.addend);
    if (overwriteULEB128(loc, val) >= 0x80)
      Err(ctx) << sec.getLocation(rel.offset) << ": ULEB128 value " << val
               << " exceeds available space; references '" << rel.sym << "'";
  }
}

// With -r, a later link can shorten an input section and move the ones after
// it. The padding before an aligned input section then needs an
// R_BEDROCK_ALIGN. The call without a section, after all input sections, writes
// these relocations.
bool Bedrock::synthesizeAlign(uint64_t &dot, InputSection *sec) {
  using ELFT = object::ELF64LE;
  if (sec) {
    Relocs<ELFT::Rela> rels = sec->relsOrRelas<ELFT>().relas;
    if (!baseSec) {
      if (llvm::any_of(rels, [](const ELFT::Rela &rel) {
            return rel.getType(false) == R_BEDROCK_RELAX ||
                   rel.getType(false) == R_BEDROCK_ALIGN;
          }))
        baseSec = sec;
      return false;
    }
    if (sec->addralign < 2)
      return false;
    synthesizedAligns.emplace_back(dot - baseSec->getVA(), sec->addralign - 1);
    dot += sec->addralign - 1;
    return true;
  }
  if (!baseSec)
    return false;

  // A copy of the relocation section with the new relocations at its end.
  auto *file = cast<ObjFile<ELFT>>(baseSec->file);
  auto *oldRelSec =
      cast<InputSection>(file->getSections()[baseSec->relSecIdx]);
  Relocs<ELFT::Rela> rels = baseSec->relsOrRelas<ELFT>().relas;
  baseSec = nullptr;
  if (synthesizedAligns.empty())
    return false;
  auto *newRelSec = make<InputSection>(*oldRelSec);
  const size_t count = rels.size() + synthesizedAligns.size();
  auto *relas = makeThreadLocalN<ELFT::Rela>(count);
  ELFT::Rela *next = llvm::copy(rels, relas);
  for (auto [offset, padding] : synthesizedAligns) {
    next->r_offset = offset;
    next->setSymbolAndType(0, R_BEDROCK_ALIGN, false);
    next->r_addend = padding;
    ++next;
  }
  synthesizedAligns.clear();
  newRelSec->content_ = reinterpret_cast<uint8_t *>(relas);
  newRelSec->size = count * sizeof(ELFT::Rela);
  for (SectionCommand *cmd : newRelSec->getParent()->commands)
    if (auto *isd = dyn_cast<InputSectionDescription>(cmd))
      llvm::replace(isd->sections, oldRelSec, newRelSec);
  return false;
}

// Replace the TLSDESC sequence with MOV tpoff, R0. The instruction covers the
// bytes of LEA and CALL.
static void relaxTlsDescToLe(Ctx &ctx, uint8_t *loc, const Relocation &rel,
                             uint64_t val, unsigned fieldSize) {
  size_t leaSize = getTlsDescLea(fieldSize).size();
  size_t size = leaSize + getTlsDescCall().size();
  size_t fieldOffset = leaSize - fieldSize;
  // The addend holds the offset of the field, which is not part of the offset
  // from the thread pointer.
  uint64_t tpoff = val - fieldOffset;
  if (fieldSize == 4)
    checkInt(ctx, loc, tpoff, 32, rel);
  SmallVector<uint8_t, 8> field;
  for (unsigned i = 0; i != fieldSize; ++i)
    field.push_back(tpoff >> (i * 8));
  auto mov = BedrockISA::encodeForm(
      BedrockISA::Form::MOV_simm_reg,
      {{'d', 0}, {'w', Log2_32(fieldSize)}}, field);
  assert(mov.size() <= size && "the replacement does not fit");
  mov.resize(size, 0);
  mov[0] = (mov[0] & 0xc3) | ((size - 3) << 2);
  llvm::copy(mov, loc - fieldOffset);
}

void Bedrock::relocate(uint8_t *loc, const Relocation &rel,
                       uint64_t val) const {
  switch (rel.type) {
  case R_BEDROCK_NONE:
    break;
  case R_BEDROCK_ABS8:
    checkUInt(ctx, loc, val, 8, rel);
    *loc = val;
    break;
  case R_BEDROCK_ABS16:
    checkUInt(ctx, loc, val, 16, rel);
    write16le(loc, val);
    break;
  case R_BEDROCK_ABS32S:
    checkInt(ctx, loc, val, 32, rel);
    write32le(loc, val);
    break;
  case R_BEDROCK_ABS64:
  case R_BEDROCK_IMM64:
  case R_BEDROCK_DISP64:
  case R_BEDROCK_RELATIVE:
  case R_BEDROCK_GLOB_DAT:
  case R_BEDROCK_JUMP_SLOT:
  case R_BEDROCK_IRELATIVE:
  case R_BEDROCK_GOT64:
  case R_BEDROCK_GOTPCREL64:
  case R_BEDROCK_GOTOFF64:
  case R_BEDROCK_GOT_BASE_PCREL64:
  case R_BEDROCK_PLT64:
  case R_BEDROCK_TLS_OFFSET64:
    write64le(loc, val);
    break;
  case R_BEDROCK_TLSDESC_GOTPCREL64:
    if (rel.expr == R_RELAX_TLS_GD_TO_LE) {
      relaxTlsDescToLe(ctx, loc, rel, val, 8);
      break;
    }
    write64le(loc, val);
    break;
  case R_BEDROCK_IMM8S:
  case R_BEDROCK_DISP8S:
    checkInt(ctx, loc, val, 8, rel);
    *loc = val;
    break;
  case R_BEDROCK_IMM16S:
  case R_BEDROCK_DISP16S:
    checkInt(ctx, loc, val, 16, rel);
    write16le(loc, val);
    break;
  case R_BEDROCK_IMM32S:
  case R_BEDROCK_DISP32S:
    checkInt(ctx, loc, val, 32, rel);
    write32le(loc, val);
    break;
  case R_BEDROCK_PCREL8S:
    checkInt(ctx, loc, val, 8, rel);
    *loc = val;
    break;
  case R_BEDROCK_PCREL16S:
    checkInt(ctx, loc, val, 16, rel);
    write16le(loc, val);
    break;
  case R_BEDROCK_PCREL32S:
  case R_BEDROCK_GOTPCREL32S:
  case R_BEDROCK_GOTOFF32S:
  case R_BEDROCK_GOT_BASE_PCREL32S:
  case R_BEDROCK_TLS_OFFSET32S:
  case R_BEDROCK_TLSDESC_GOTPCREL32S:
    if (rel.type == R_BEDROCK_TLSDESC_GOTPCREL32S &&
        rel.expr == R_RELAX_TLS_GD_TO_LE) {
      relaxTlsDescToLe(ctx, loc, rel, val, 4);
      break;
    }
    checkInt(ctx, loc, val, 32, rel);
    write32le(loc, val);
    break;
  case R_BEDROCK_PCREL64:
    write64le(loc, val);
    break;
  case R_BEDROCK_BRDISP8S:
    checkInt(ctx, loc, val, 8, rel);
    *loc = val;
    break;
  case R_BEDROCK_BRDISP16S:
  case R_BEDROCK_CALL16S:
  case R_BEDROCK_PLT16S:
    checkInt(ctx, loc, val, 16, rel);
    write16le(loc, val);
    break;
  case R_BEDROCK_CALL19S:
  case R_BEDROCK_PLT19S:
    // The field is in the opcode, where the most significant bit is first.
    checkInt(ctx, loc, val, 19, rel);
    loc[0] = (loc[0] & 0xf8) | ((val >> 16) & 7);
    loc[1] = val >> 8;
    loc[2] = val;
    break;
  case R_BEDROCK_BRDISP32S:
  case R_BEDROCK_CALL32S:
  case R_BEDROCK_PLT32S:
    checkInt(ctx, loc, val, 32, rel);
    write32le(loc, val);
    break;
  case R_BEDROCK_SECTION_REL32:
    checkUInt(ctx, loc, val, 32, rel);
    write32le(loc, val);
    break;
  case R_BEDROCK_SECTION_REL64:
    write64le(loc, val);
    break;
  case R_BEDROCK_TLSDESC_CALL:
    break;
  case R_BEDROCK_SET6:
    *loc = (*loc & 0xc0) | (val & 0x3f);
    break;
  case R_BEDROCK_SUB6:
    *loc = (*loc & 0xc0) | ((*loc - val) & 0x3f);
    break;
  case R_BEDROCK_SET8:
    *loc = val;
    break;
  case R_BEDROCK_ADD8:
    *loc += val;
    break;
  case R_BEDROCK_SUB8:
    *loc -= val;
    break;
  case R_BEDROCK_SET16:
    write16le(loc, val);
    break;
  case R_BEDROCK_ADD16:
    write16le(loc, read16le(loc) + val);
    break;
  case R_BEDROCK_SUB16:
    write16le(loc, read16le(loc) - val);
    break;
  case R_BEDROCK_SET32:
    write32le(loc, val);
    break;
  case R_BEDROCK_ADD32:
    write32le(loc, read32le(loc) + val);
    break;
  case R_BEDROCK_SUB32:
    write32le(loc, read32le(loc) - val);
    break;
  case R_BEDROCK_ADD64:
    write64le(loc, read64le(loc) + val);
    break;
  case R_BEDROCK_SUB64:
    write64le(loc, read64le(loc) - val);
    break;
  case R_BEDROCK_TLSDESC:
    // Dynamic loaders consume a two-word descriptor. The RELA addend is
    // represented in its second word for static relocation processing.
    write64le(loc + 8, val);
    break;
  default:
    Err(ctx) << getErrorLoc(ctx, loc) << "unrecognized relocation " << rel.type;
  }
}

void Bedrock::writeGotPltHeader(uint8_t *buf) const {
  // GOTPLT[0] is _DYNAMIC. GOTPLT[1] and GOTPLT[2] are initialized to zero
  // and reserved for the loader's object handle and resolver entry point.
  write64le(buf, ctx.mainPart->dynamic->getVA());
  write64le(buf + 8, 0);
  write64le(buf + 16, 0);
}

void Bedrock::writeGotPlt(uint8_t *buf, const Symbol &) const {
  // The loader eagerly publishes the resolved target before application code.
  write64le(buf, 0);
}

void Bedrock::writeIgotPlt(uint8_t *buf, const Symbol &) const {
  write64le(buf, 0);
}

void Bedrock::writePlt(uint8_t *buf, const Symbol &sym,
                       uint64_t pltEntryAddr) const {
  memset(buf, BedrockISA::encodeForm(BedrockISA::Form::NOP_none, {})[0],
         pltEntrySize);
  // jmp.q [pc + disp64]. PC is the address of the entry.
  uint64_t disp = sym.getGotPltVA(ctx) - pltEntryAddr;
  SmallVector<uint8_t, 2> descriptor;
  uint8_t ea = BedrockISA::encodeEA(BedrockISA::EAForm::EA_PCDISP, {{'d', 3}},
                                    descriptor);
  uint8_t field[8];
  write64le(field, disp);
  llvm::copy(BedrockISA::encodeForm(BedrockISA::Form::JMP_ea,
                                    {{'z', 1}, {'e', ea}}, field),
             buf);
}

void elf::setBedrockTargetInfo(Ctx &ctx) {
  ctx.target.reset(new Bedrock(ctx));
}
