class c_1703732_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703732_6;
    c_1703732_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxzx1z0x01x1z10x0zxx1z011z0z11zzxxxxxxzxzxzzxzxzxzxxzxxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
