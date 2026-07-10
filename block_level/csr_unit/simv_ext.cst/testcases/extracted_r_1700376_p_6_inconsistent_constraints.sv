class c_1700376_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700376_6;
    c_1700376_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x000zxxzzx1z0x10zx10z1z11z0z10zxxxzzxzzxzzzzxzzzzxxzzzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
