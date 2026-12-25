library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Instruction_Decoder is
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
end Instruction_Decoder;

architecture Behavioral of Instruction_Decoder is
begin

    process (Ins)
        variable opcode : STD_LOGIC_VECTOR (3 downto 0);
        variable rd_v   : STD_LOGIC_VECTOR (2 downto 0);
        variable ra_v   : STD_LOGIC_VECTOR (2 downto 0);
        variable rb_v   : STD_LOGIC_VECTOR (2 downto 0);
    begin
        opcode := Ins(15 downto 12);
        rd_v   := Ins(11 downto 9);
        ra_v   := Ins(8 downto 6);
        rb_v   := Ins(5 downto 3);

        ALU_Op        <= "0000";
        Reg_Dest      <= "000";
        Reg_Sel1      <= "000";
        Reg_Sel2      <= "000";
        Imm_Val       <= (others => '0');
        Imm_Sel       <= '0';
        Reg_Write     <= '0';
        Flag_Write    <= '0';
        Jump          <= '0';
        Jump_Addr     <= "000";
        Branch_En     <= '0';
        Branch_Type   <= '0';
        Branch_Offset <= "000";

        case opcode is
            when "0000" | "0001" | "0010" | "0011" | "0100" | "0101" | "0110" =>
                ALU_Op   <= opcode;
                Reg_Dest <= rd_v;
                Reg_Sel1 <= ra_v;
                Reg_Sel2 <= rb_v;
                if rd_v /= "000" then
                    Reg_Write <= '1';
                end if;
                if Ins /= x"0000" then
                    Flag_Write <= '1';
                end if;

            when "0111" =>
                ALU_Op     <= "0111";
                Reg_Dest   <= rd_v;
                Reg_Sel1   <= ra_v;
                Flag_Write <= '1';
                if rd_v /= "000" then
                    Reg_Write <= '1';
                end if;

            when "1000" =>
                ALU_Op     <= "0000";
                Reg_Dest   <= rd_v;
                Reg_Sel1   <= ra_v;
                Imm_Val    <= std_logic_vector(resize(signed(Ins(5 downto 0)), 16));
                Imm_Sel    <= '1';
                Flag_Write <= '1';
                if rd_v /= "000" then
                    Reg_Write <= '1';
                end if;

            when "1001" =>
                ALU_Op     <= "0100";
                Reg_Dest   <= rd_v;
                Reg_Sel1   <= ra_v;
                Imm_Val    <= "0000000000" & Ins(5 downto 0);
                Imm_Sel    <= '1';
                Flag_Write <= '1';
                if rd_v /= "000" then
                    Reg_Write <= '1';
                end if;

            when "1010" =>
                ALU_Op     <= "0101";
                Reg_Dest   <= rd_v;
                Reg_Sel1   <= rd_v;
                Imm_Val    <= "00000000" & Ins(8 downto 1);
                Imm_Sel    <= '1';
                Flag_Write <= '1';
                if rd_v /= "000" then
                    Reg_Write <= '1';
                end if;

            when "1011" =>
                ALU_Op     <= "0101";
                Reg_Dest   <= rd_v;
                Reg_Sel1   <= "000";
                Imm_Val    <= Ins(8 downto 1) & "00000000";
                Imm_Sel    <= '1';
                Flag_Write <= '1';
                if rd_v /= "000" then
                    Reg_Write <= '1';
                end if;

            when "1100" =>
                Jump      <= '1';
                Jump_Addr <= Ins(2 downto 0);

            when "1101" =>
                Reg_Sel1      <= rd_v;
                Reg_Sel2      <= ra_v;
                Branch_En     <= '1';
                Branch_Type   <= '0';
                Branch_Offset <= rb_v;

            when "1110" =>
                Reg_Sel1      <= rd_v;
                Reg_Sel2      <= ra_v;
                Branch_En     <= '1';
                Branch_Type   <= '1';
                Branch_Offset <= rb_v;

            when others =>
                null;
        end case;
    end process;

end Behavioral;
