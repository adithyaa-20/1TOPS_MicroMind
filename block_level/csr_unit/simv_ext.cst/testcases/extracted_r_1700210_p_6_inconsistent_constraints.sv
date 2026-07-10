class c_1700210_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700210_6;
    c_1700210_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx1xx10zz1xx0xzzxx1100101zzz01xzxxxxzzzzxzzzzzzxxxxxxxxxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
