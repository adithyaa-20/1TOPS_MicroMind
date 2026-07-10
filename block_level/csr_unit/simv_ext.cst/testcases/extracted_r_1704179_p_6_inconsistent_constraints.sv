class c_1704179_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704179_6;
    c_1704179_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x1x001z010xxx1xz1z11zz01zz0z11xzzxxxxzxxxzzzzzxzxzzzxxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
