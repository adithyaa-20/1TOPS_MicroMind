class c_1704143_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704143_6;
    c_1704143_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xx0zxzz00x1xzxx11z11xx0z0z111xzxzzzzzxxzxxxxxxxzxxzxxzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
