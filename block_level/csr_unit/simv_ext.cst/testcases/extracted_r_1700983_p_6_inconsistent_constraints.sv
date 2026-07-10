class c_1700983_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700983_6;
    c_1700983_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x11110xx0xz101x1x1xx011x00zxx1zxzxzzxzxxzzzxxxxxxxzxzxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
