class c_1700748_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700748_6;
    c_1700748_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11xx1xz0zx0x1x1z1x010xx110zz1xzxxxzxxxzzxxxxzzzzxxzzzxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
