class c_1704136_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704136_6;
    c_1704136_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0xx00x1zxz1zx0xzxx110x000111x0zxzxzxzxxxzxzxzzxzzxzzzxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
