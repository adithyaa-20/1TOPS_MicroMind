class c_385_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_385_5;
    c_385_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xx01xxz1xxz00x11x1z100xz0zz1xzxxzxzzxxxzzxxxzzxzzzxzzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
