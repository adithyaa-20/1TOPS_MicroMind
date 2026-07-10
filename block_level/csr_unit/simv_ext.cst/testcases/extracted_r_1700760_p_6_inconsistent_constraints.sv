class c_1700760_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700760_6;
    c_1700760_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0xx000x1zz0011x0010xzz10zxzx1xxzzxzxzxzxzxxzzzzzxxzzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
