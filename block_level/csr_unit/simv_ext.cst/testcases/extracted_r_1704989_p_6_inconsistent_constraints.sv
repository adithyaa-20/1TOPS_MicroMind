class c_1704989_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704989_6;
    c_1704989_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz1110z0x000zz11xx11z0z0x1z0xz1zzxxzxxzxzzxxzzzxzxzxxzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
