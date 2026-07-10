class c_1700807_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700807_6;
    c_1700807_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1z1zxzzz01xzzxzz1z0000111x10zzzxxzxxzzzzxxxzxxxzzxxzzzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
