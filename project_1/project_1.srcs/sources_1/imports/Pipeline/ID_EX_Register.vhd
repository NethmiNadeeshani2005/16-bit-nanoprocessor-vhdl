library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ID_EX_Register is
    Port (
        Clk               : in  STD_LOGIC;
        Res               : in  STD_LOGIC;
        En                : in  STD_LOGIC;
        Flush             : in  STD_LOGIC;
        PC_In             : in  STD_LOGIC_VECTOR (2 downto 0);
        ALU_Op_In         : in  STD_LOGIC_VECTOR (3 downto 0);
        Op_A_In           : in  STD_LOGIC_VECTOR (15 downto 0);
        Op_B_In           : in  STD_LOGIC_VECTOR (15 downto 0);
        Imm_Val_In        : in  STD_LOGIC_VECTOR (15 downto 0);
        Reg_Dest_In       : in  STD_LOGIC_VECTOR (2 downto 0);
        Reg_Sel1_In       : in  STD_LOGIC_VECTOR (2 downto 0);
        Reg_Sel2_In       : in  STD_LOGIC_VECTOR (2 downto 0);
        Reg_Write_In      : in  STD_LOGIC;
        Flag_Write_In     : in  STD_LOGIC;
        Jump_In           : in  STD_LOGIC;
        Jump_Addr_In      : in  STD_LOGIC_VECTOR (2 downto 0);
        Branch_En_In      : in  STD_LOGIC;
        Branch_Type_In    : in  STD_LOGIC;
        Branch_Offset_In  : in  STD_LOGIC_VECTOR (2 downto 0);
        PC_Out            : out STD_LOGIC_VECTOR (2 downto 0) := "000";
        ALU_Op_Out        : out STD_LOGIC_VECTOR (3 downto 0) := "0000";
        Op_A_Out          : out STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
        Op_B_Out          : out STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
        Imm_Val_Out       : out STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
        Reg_Dest_Out      : out STD_LOGIC_VECTOR (2 downto 0) := "000";
        Reg_Sel1_Out      : out STD_LOGIC_VECTOR (2 downto 0) := "000";
        Reg_Sel2_Out      : out STD_LOGIC_VECTOR (2 downto 0) := "000";
        Reg_Write_Out     : out STD_LOGIC := '0';
        Flag_Write_Out    : out STD_LOGIC := '0';
        Jump_Out          : out STD_LOGIC := '0';
        Jump_Addr_Out     : out STD_LOGIC_VECTOR (2 downto 0) := "000";
        Branch_En_Out     : out STD_LOGIC := '0';
        Branch_Type_Out   : out STD_LOGIC := '0';
        Branch_Offset_Out : out STD_LOGIC_VECTOR (2 downto 0) := "000"
    );
end ID_EX_Register;

architecture Behavioral of ID_EX_Register is
begin

    process (Clk)
    begin
        if rising_edge(Clk) then
            if Res = '1' or Flush = '1' then
                PC_Out            <= "000";
                ALU_Op_Out        <= "0000";
                Op_A_Out          <= (others => '0');
                Op_B_Out          <= (others => '0');
                Imm_Val_Out       <= (others => '0');
                Reg_Dest_Out      <= "000";
                Reg_Sel1_Out      <= "000";
                Reg_Sel2_Out      <= "000";
                Reg_Write_Out     <= '0';
                Flag_Write_Out    <= '0';
                Jump_Out          <= '0';
                Jump_Addr_Out     <= "000";
                Branch_En_Out     <= '0';
                Branch_Type_Out   <= '0';
                Branch_Offset_Out <= "000";
            elsif En = '1' then
                PC_Out            <= PC_In;
                ALU_Op_Out        <= ALU_Op_In;
                Op_A_Out          <= Op_A_In;
                Op_B_Out          <= Op_B_In;
                Imm_Val_Out       <= Imm_Val_In;
                Reg_Dest_Out      <= Reg_Dest_In;
                Reg_Sel1_Out      <= Reg_Sel1_In;
                Reg_Sel2_Out      <= Reg_Sel2_In;
                Reg_Write_Out     <= Reg_Write_In;
                Flag_Write_Out    <= Flag_Write_In;
                Jump_Out          <= Jump_In;
                Jump_Addr_Out     <= Jump_Addr_In;
                Branch_En_Out     <= Branch_En_In;
                Branch_Type_Out   <= Branch_Type_In;
                Branch_Offset_Out <= Branch_Offset_In;
            end if;
        end if;
    end process;

end Behavioral;
