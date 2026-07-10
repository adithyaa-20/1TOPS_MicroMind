class c_1703292_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703292_6;
    c_1703292_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxxzx00100001zx01xxxz0zzz0000xxzzzzxxzxxzxxzzxzxxzzzxzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
