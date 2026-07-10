class c_1701148_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701148_6;
    c_1701148_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1x1xz0zz000z1zx101x01xx0zzzz1xzzzzzzzzzxzzzzzxzxzxzxxzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
