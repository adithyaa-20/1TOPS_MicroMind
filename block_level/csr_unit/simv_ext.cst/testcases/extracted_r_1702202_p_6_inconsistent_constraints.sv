class c_1702202_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702202_6;
    c_1702202_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0000zx0z10zzzx10x111zz10z0z00xzxzzxzxzxxxxxxxzxzzxxxxxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
