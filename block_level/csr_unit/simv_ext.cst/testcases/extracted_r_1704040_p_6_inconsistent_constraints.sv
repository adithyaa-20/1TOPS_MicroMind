class c_1704040_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704040_6;
    c_1704040_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110x1zz00x1100xxx01x1z00xxx1z0x1zzxxxxxzzzzxxzxzzzxzzxzxxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
