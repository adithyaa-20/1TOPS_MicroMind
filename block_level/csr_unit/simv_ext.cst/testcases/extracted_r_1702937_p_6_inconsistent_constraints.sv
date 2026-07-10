class c_1702937_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702937_6;
    c_1702937_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzxx0z010xz010xx0001zz10xz01xzzxxzxzxzzxxxxzxxxzxxzxzzxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
