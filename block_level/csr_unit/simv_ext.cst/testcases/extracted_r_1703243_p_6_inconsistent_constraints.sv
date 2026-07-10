class c_1703243_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703243_6;
    c_1703243_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zz001z1zz01x010xx1x11xx11xx0xxzxzxzxxzxxxxzzxzxzzzxxxzxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
