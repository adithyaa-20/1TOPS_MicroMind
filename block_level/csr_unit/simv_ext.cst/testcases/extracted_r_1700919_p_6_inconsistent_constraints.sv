class c_1700919_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700919_6;
    c_1700919_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x1xx00011x0000x1xzx01x010xzxz1xzxxxzzzxxzzzzxzxzzzxzxxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
