class c_1703312_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703312_6;
    c_1703312_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz0z010xxxzx10x1100011x1zxzx10zxzxxxxxzxxxzzzxzxzxxxxxzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
