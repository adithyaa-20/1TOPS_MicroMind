class c_1704383_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704383_6;
    c_1704383_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzxzzzx0zx00x110z1xx0xx0zxzxz0xzxzxxxxxxzzxzzxzxxxzxzzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
