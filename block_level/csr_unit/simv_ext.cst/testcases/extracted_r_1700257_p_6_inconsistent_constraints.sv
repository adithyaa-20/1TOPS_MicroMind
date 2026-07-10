class c_1700257_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700257_6;
    c_1700257_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1001xz011x10x11xzzz010x0z101z0xzzxxzxzzzzzzxxzxzzxzxzzzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
