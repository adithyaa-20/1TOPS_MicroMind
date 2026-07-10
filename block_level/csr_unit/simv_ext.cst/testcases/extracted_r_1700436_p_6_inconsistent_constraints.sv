class c_1700436_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700436_6;
    c_1700436_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz111x1z1x111xz01111z1x0x10z00x1zxxzxxzzzxxxxxzxzxzxzzxxxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
