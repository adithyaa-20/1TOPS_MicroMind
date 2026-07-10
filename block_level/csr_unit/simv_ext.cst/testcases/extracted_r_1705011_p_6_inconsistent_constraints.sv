class c_1705011_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705011_6;
    c_1705011_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx01xz1101zz0xz0011x1xx0zxx1zz1xzxzzzxzxxzzxxzzzzzxxzxzzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
