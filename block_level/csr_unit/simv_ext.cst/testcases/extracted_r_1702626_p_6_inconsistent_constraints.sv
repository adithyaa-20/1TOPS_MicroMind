class c_1702626_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702626_6;
    c_1702626_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx001z1z11z0001x01xz001011111zxxxxzzxzzzzzzzxxxzxzzxxxxxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
