class c_1704430_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704430_6;
    c_1704430_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111zx11001z1100zxxzzzzx10z1xxzzzzxzzzzzxxxzzzzxxxzxxxzzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
