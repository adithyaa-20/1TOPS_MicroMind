class c_1703381_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703381_6;
    c_1703381_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1001x00x0zx110z10xzzz10011z0z0z1xxxzzzzzxxxzxzzzzzzxzxzxxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
