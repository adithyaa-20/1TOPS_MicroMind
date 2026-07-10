class c_1704216_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704216_6;
    c_1704216_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11xx110xz01011x01xx1z11zzzzz1xzzxxxxxxzzxxxzzxzxxzzzxxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
