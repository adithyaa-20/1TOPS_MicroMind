class c_1704927_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704927_6;
    c_1704927_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101z0z0xxx000xx10xzx01zzzxz0001xxxzzzxzxzxzxzzxzzzzzxxzzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
