class c_1702587_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702587_6;
    c_1702587_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01xxxxz0xxzxx0xzz0zxxz1x110zxxxxxxxzxxzxxzzzxzxzzxzzxxxzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
