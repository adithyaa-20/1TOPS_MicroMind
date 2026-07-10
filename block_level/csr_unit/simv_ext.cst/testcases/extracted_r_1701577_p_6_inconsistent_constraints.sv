class c_1701577_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701577_6;
    c_1701577_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101zxz00zz0z1xz01010101zxzz1x0z1xzxxzzzxxxzxzzxzxxxxzzzzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
