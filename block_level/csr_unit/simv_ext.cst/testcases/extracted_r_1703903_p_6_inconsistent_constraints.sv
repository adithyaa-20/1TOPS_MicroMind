class c_1703903_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703903_6;
    c_1703903_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z000111z1x0z000xx100z110xz100x0zxxzxzxzxzzxxxxzzxxzxzzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
