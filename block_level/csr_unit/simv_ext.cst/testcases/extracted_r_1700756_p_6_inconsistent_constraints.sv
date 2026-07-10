class c_1700756_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700756_6;
    c_1700756_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11010011x1z1xx0xz011zz0001x10011zxzzxxxxzzzxzzxxxzxzxzxzzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
