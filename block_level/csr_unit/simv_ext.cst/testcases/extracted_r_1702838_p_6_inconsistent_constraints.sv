class c_1702838_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702838_6;
    c_1702838_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101zz01010xx1xxxz1xz01xz00zz1z1xzxxzxxxxzzxxxxzxxzxxxzxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
