class c_1704295_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704295_6;
    c_1704295_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100x11x0zzzz1011x1xzxzzz1z0xxzxzxxxzzzxxzzzxzxxzzzzxxxxxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
