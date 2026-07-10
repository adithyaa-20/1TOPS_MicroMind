class c_1704101_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704101_6;
    c_1704101_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x111xzxzxz1z110xx11zz1zz0z101zzzzzxxxxxzxzzzxxzxzxzxxxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
