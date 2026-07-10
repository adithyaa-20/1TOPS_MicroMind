class c_1700604_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700604_6;
    c_1700604_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11x0z01xx11010xx010110x1xz0xxxzxzzxxzxzxzxxzxxzxxzzxzzxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
