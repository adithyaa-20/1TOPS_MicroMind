class c_1702248_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702248_6;
    c_1702248_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz1100z10zxz0xxz1xx10001x1xzx11xxxzzzxxxzzzzxzxzzzzxzzzzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
