class c_1700196_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700196_6;
    c_1700196_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0x1xx001z1xz1100x1xz1zz1010zxxzxzxxxxzzzzxxxxzxxxxzzzzxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
