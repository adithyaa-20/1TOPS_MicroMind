class c_1701523_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701523_6;
    c_1701523_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zzzz1011z10z1x011z0zxxzx100z00xzxzxzzxxzzxxxxxxzzxzzzxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
