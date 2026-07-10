class c_1702497_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702497_6;
    c_1702497_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011xxx0xx101z111z01zz1z101z1110xxxzxxzxzxxxzxxzxzzzzxzzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
