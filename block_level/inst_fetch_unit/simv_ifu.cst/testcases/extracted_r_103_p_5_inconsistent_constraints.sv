class c_103_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_103_5;
    c_103_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx1zxz1z0101x01z01z11z1xxxx0zz1zzxxxxzzzzxzxzzxxzxxzxxzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
