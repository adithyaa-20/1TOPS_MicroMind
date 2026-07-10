class c_1702567_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702567_6;
    c_1702567_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx1xzx0xxxx10xx0zxxz0x1xz0010xxxzzxxxzzxxzxxxzxzxxxzzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
