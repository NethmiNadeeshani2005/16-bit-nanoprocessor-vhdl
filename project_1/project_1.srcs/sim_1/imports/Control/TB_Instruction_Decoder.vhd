library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Instruction_Decoder is
end TB_Instruction_Decoder;

architecture Behavioral of TB_Instruction_Decoder is

    component Instruction_Decoder
        Port (
            Ins           : in  STD_LOGIC_VECTOR (15 downto 0);
            ALU_Op        : out STD_LOGIC_VECTOR (3 downto 0);
            Reg_Dest      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel1      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel2      : out STD_LOGIC_VECTOR (2 downto 0);
            Imm_Val       : out STD_LOGIC_VECTOR (15 downto 0);
            Imm_Sel       : out STD_LOGIC;
            Reg_Write     : out STD_LOGIC;
            Flag_Write    : out STD_LOGIC;
            Jump          : out STD_LOGIC;
            Jump_Addr     : out STD_LOGIC_VECTOR (2 downto 0);
            Branch_En     : out STD_LOGIC;
            Branch_Type   : out STD_LOGIC;
            Branch_Offset : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    signal Ins_tb           : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal ALU_Op_tb        : STD_LOGIC_VECTOR (3 downto 0);
    signal Reg_Dest_tb      : STD_LOGIC_VECTOR (2 downto 0);
    signal Reg_Sel1_tb      : STD_LOGIC_VECTOR (2 downto 0);
    signal Reg_Sel2_tb      : STD_LOGIC_VECTOR (2 downto 0);
    signal Imm_Val_tb       : STD_LOGIC_VECTOR (15 downto 0);
    signal Imm_Sel_tb       : STD_LOGIC;
    signal Reg_Write_tb     : STD_LOGIC;
    signal Flag_Write_tb    : STD_LOGIC;
    signal Jump_tb          : STD_LOGIC;
    signal Jump_Addr_tb     : STD_LOGIC_VECTOR (2 downto 0);
    signal Branch_En_tb     : STD_LOGIC;
    signal Branch_Type_tb   : STD_LOGIC;
    signal Branch_Offset_tb : STD_LOGIC_VECTOR (2 downto 0);

begin

    UUT : Instruction_Decoder
        port map (
            Ins           => Ins_tb,
            ALU_Op        => ALU_Op_tb,
            Reg_Dest      => Reg_Dest_tb,
            Reg_Sel1      => Reg_Sel1_tb,
            Reg_Sel2      => Reg_Sel2_tb,
            Imm_Val       => Imm_Val_tb,
            Imm_Sel       => Imm_Sel_tb,
            Reg_Write     => Reg_Write_tb,
            Flag_Write    => Flag_Write_tb,
            Jump          => Jump_tb,
            Jump_Addr     => Jump_Addr_tb,
            Branch_En     => Branch_En_tb,
            Branch_Type   => Branch_Type_tb,
            Branch_Offset => Branch_Offset_tb
        );

    stim_proc : process
        procedure check_ins (
            ins_val   : STD_LOGIC_VECTOR (15 downto 0);
            exp_alu   : STD_LOGIC_VECTOR (3 downto 0);
            exp_rd    : STD_LOGIC_VECTOR (2 downto 0);
            exp_s1    : STD_LOGIC_VECTOR (2 downto 0);
            exp_s2    : STD_LOGIC_VECTOR (2 downto 0);
            exp_imm   : STD_LOGIC_VECTOR (15 downto 0);
            exp_isel  : STD_LOGIC;
            exp_rw    : STD_LOGIC;
            exp_fw    : STD_LOGIC;
            exp_jmp   : STD_LOGIC;
            exp_ja    : STD_LOGIC_VECTOR (2 downto 0);
            exp_ben   : STD_LOGIC;
            exp_bt    : STD_LOGIC;
            exp_boff  : STD_LOGIC_VECTOR (2 downto 0);
            label_s   : string
        ) is
        begin
            Ins_tb <= ins_val;
            wait for 20 ns;
            assert (ALU_Op_tb = exp_alu and
                    Reg_Dest_tb = exp_rd and
                    Reg_Sel1_tb = exp_s1 and
                    Reg_Sel2_tb = exp_s2 and
                    Imm_Val_tb = exp_imm and
                    Imm_Sel_tb = exp_isel and
                    Reg_Write_tb = exp_rw and
                    Flag_Write_tb = exp_fw and
                    Jump_tb = exp_jmp and
                    Jump_Addr_tb = exp_ja and
                    Branch_En_tb = exp_ben and
                    Branch_Type_tb = exp_bt and
                    Branch_Offset_tb = exp_boff)
                report "TB_Instruction_Decoder failed: " & label_s
                severity error;
        end procedure;
    begin
        check_ins(x"0000", "0000", "000", "000", "000", x"0000", '0', '0', '0', '0', "000", '0', '0', "000", "NOP (ADD R0,R0,R0)");
        check_ins(x"0650", "0000", "011", "001", "010", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "ADD R3,R1,R2");
        check_ins(x"1888", "0001", "100", "010", "001", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "SUB R4,R2,R1");
        check_ins(x"2AE0", "0010", "101", "011", "100", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "MUL R5,R3,R4");
        check_ins(x"3D50", "0011", "110", "101", "010", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "DIV R6,R5,R2");
        check_ins(x"4298", "0100", "001", "010", "011", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "AND R1,R2,R3");
        check_ins(x"54E0", "0101", "010", "011", "100", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "OR R2,R3,R4");
        check_ins(x"6E70", "0110", "111", "001", "110", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "XOR R7,R1,R6");
        check_ins(x"73C0", "0111", "001", "111", "000", x"0000", '0', '1', '1', '0', "000", '0', '0', "000", "NOT R1,R7");

        check_ins(x"821F", "0000", "001", "000", "000", x"001F", '1', '1', '1', '0', "000", '0', '0', "000", "ADDI R1,R0,+31");
        check_ins(x"847C", "0000", "010", "001", "000", x"FFFC", '1', '1', '1', '0', "000", '0', '0', "000", "ADDI R2,R1,-4");
        check_ins(x"96BF", "0100", "011", "010", "000", x"003F", '1', '1', '1', '0', "000", '0', '0', "000", "ANDI R3,R2,0x3F");
        check_ins(x"A954", "0101", "100", "100", "000", x"00AA", '1', '1', '1', '0', "000", '0', '0', "000", "ORI R4,0xAA");
        check_ins(x"BB9A", "0101", "101", "000", "000", x"CD00", '1', '1', '1', '0', "000", '0', '0', "000", "LUI R5,0xCD");

        check_ins(x"C005", "0000", "000", "000", "000", x"0000", '0', '0', '0', '1', "101", '0', '0', "000", "JMP 5");
        check_ins(x"D2B0", "0000", "000", "001", "010", x"0000", '0', '0', '0', '0', "000", '1', '0', "110", "BEQ R1,R2,-2");
        check_ins(x"E710", "0000", "000", "011", "100", x"0000", '0', '0', '0', '0', "000", '1', '1', "010", "BLT R3,R4,+2");
        check_ins(x"FFFF", "0000", "000", "000", "000", x"0000", '0', '0', '0', '0', "000", '0', '0', "000", "Reserved 1111");
        check_ins(x"0050", "0000", "000", "001", "010", x"0000", '0', '0', '1', '0', "000", '0', '0', "000", "ADD R0,R1,R2 (Rd=R0 no write)");

        report "TB_Instruction_Decoder completed successfully" severity note;
        wait;
    end process;

end Behavioral;
