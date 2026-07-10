class c_1704688_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704688_6;
    c_1704688_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxz0zxzx1000xxxx111xzxzzz111xz1zxxxxxzxzzxzxxxxxxxxzxzzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
