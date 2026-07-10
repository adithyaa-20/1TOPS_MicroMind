class c_1701677_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701677_6;
    c_1701677_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zzzz00x11z01x1xz1xzxx1x1z1z1xzzxxzzxxzzzzzzxzxxzzxzzzxxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
