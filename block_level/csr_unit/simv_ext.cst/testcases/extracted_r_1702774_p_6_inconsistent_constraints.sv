class c_1702774_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702774_6;
    c_1702774_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzz011zz0z1101xzz1001zz01zz0xzxzxxxxzxzzzxzxzxzxxzzxxxxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
