class c_1702669_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702669_6;
    c_1702669_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0xxx00zz10x0xzx0z00x10xx10z10xxxxzzxzzzzzxxzzzxzxzzxzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
