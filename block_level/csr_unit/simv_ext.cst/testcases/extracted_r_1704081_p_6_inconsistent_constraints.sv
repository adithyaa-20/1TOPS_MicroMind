class c_1704081_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704081_6;
    c_1704081_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x0x1xxx1z010z0xz110x0z0z10111xxzzxzzzxzzxzzxzxzzxxzzzzxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
