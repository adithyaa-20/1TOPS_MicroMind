class c_1704858_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704858_6;
    c_1704858_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010z10xxzxz1zx1xxx1x1zx1z0x0z0z0zzxzzzxzzzxxzxzzzzzzxzzxzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
