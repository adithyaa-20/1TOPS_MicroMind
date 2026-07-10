class c_1701163_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701163_6;
    c_1701163_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00xx1z0x1zx1xz01000xz010xxxz1x1xxxxxzxxxxxxxxxzxzxxzxxxzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
